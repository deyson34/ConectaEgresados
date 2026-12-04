package com.conectaegresados.servlet;

import com.conectaegresados.dao.CatalogoDAO;
import com.conectaegresados.dao.DatabaseConnection;
import com.conectaegresados.model.Usuario;
import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonParseException;
import com.google.gson.JsonParser;
import com.google.gson.JsonPrimitive;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Set;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet(name = "RestApiServlet", urlPatterns = "/api/v1/*")
public class RestApiServlet extends HttpServlet {

    private static final int TAMANO_MAXIMO_JSON = 16 * 1024;
    private static final Set<String> CAMPOS_CURSO = Set.of(
            "titulo", "descripcion", "instructor", "duracionHoras",
            "cupoMaximo", "fechaInicio", "fechaFin");
    private static final Gson JSON = new GsonBuilder().serializeNulls().create();

    private final CatalogoDAO catalogoDAO = new CatalogoDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String path = request.getPathInfo();
        if ("/health".equals(path)) {
            responderEstado(response);
            return;
        }

        Usuario usuario = obtenerUsuarioAutenticado(request);
        if (usuario == null) {
            responderError(response, HttpServletResponse.SC_UNAUTHORIZED,
                    "unauthorized", "Inicia sesión para consultar este recurso.");
            return;
        }

        try {
            if ("/cursos".equals(path)) {
                responderJson(response, HttpServletResponse.SC_OK,
                        Map.of("data", catalogoDAO.obtenerCursos()));
                return;
            }

            if (path != null && path.startsWith("/cursos/")) {
                int idCurso = leerIdCurso(path.substring("/cursos/".length()), response);
                if (idCurso < 1) {
                    return;
                }
                Map<String, Object> curso = catalogoDAO.obtenerCurso(idCurso, usuario.getIdRol() == 1);
                if (curso == null) {
                    responderError(response, HttpServletResponse.SC_NOT_FOUND,
                            "not_found", "No se encontró el curso.");
                } else {
                    responderJson(response, HttpServletResponse.SC_OK, Map.of("data", curso));
                }
                return;
            }

            responderError(response, HttpServletResponse.SC_NOT_FOUND,
                    "not_found", "No se encontró el endpoint solicitado.");
        } catch (SQLException e) {
            responderErrorSql(response, e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        if (!"/cursos".equals(request.getPathInfo())) {
            responderError(response, HttpServletResponse.SC_NOT_FOUND,
                    "not_found", "No se encontró el endpoint solicitado.");
            return;
        }
        if (!requiereAdministrador(request, response)) {
            return;
        }

        JsonObject body = leerObjetoJson(request, response);
        if (body == null) {
            return;
        }

        try {
            CursoEntrada curso = leerCurso(body);
            int idCurso = catalogoDAO.crearCurso(curso.titulo, curso.descripcion, curso.instructor,
                    curso.duracionHoras, curso.cupoMaximo, curso.fechaInicio, curso.fechaFin);
            response.setHeader("Location", request.getRequestURL().append('/').append(idCurso).toString());
            Map<String, Object> creado = new LinkedHashMap<>();
            creado.put("idCurso", idCurso);
            creado.put("titulo", curso.titulo);
            creado.put("descripcion", curso.descripcion);
            creado.put("instructor", curso.instructor);
            creado.put("duracionHoras", curso.duracionHoras);
            creado.put("cupoMaximo", curso.cupoMaximo);
            creado.put("fechaInicio", curso.fechaInicio);
            creado.put("fechaFin", curso.fechaFin);
            creado.put("estado", "activo");
            responderJson(response, HttpServletResponse.SC_CREATED,
                    Map.of("data", creado));
        } catch (IllegalArgumentException e) {
            responderError(response, HttpServletResponse.SC_BAD_REQUEST, "invalid_course", e.getMessage());
        } catch (SQLException e) {
            responderErrorSql(response, e);
        }
    }

    @Override
    protected void doPut(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int idCurso = obtenerIdCursoDeRuta(request.getPathInfo(), response);
        if (idCurso < 1 || !requiereAdministrador(request, response)) {
            return;
        }

        JsonObject body = leerObjetoJson(request, response);
        if (body == null) {
            return;
        }

        try {
            CursoEntrada curso = leerCurso(body);
            boolean existeCurso = catalogoDAO.actualizarCurso(idCurso, curso.titulo, curso.descripcion,
                    curso.instructor, curso.duracionHoras, curso.cupoMaximo,
                    curso.fechaInicio, curso.fechaFin);
            if (!existeCurso) {
                responderError(response, HttpServletResponse.SC_NOT_FOUND,
                        "not_found", "No se encontró el curso.");
                return;
            }
            Map<String, Object> actualizado = catalogoDAO.obtenerCurso(idCurso, true);
            if (actualizado == null) {
                responderError(response, HttpServletResponse.SC_NOT_FOUND,
                        "not_found", "No se encontró el curso.");
                return;
            }
            responderJson(response, HttpServletResponse.SC_OK, Map.of("data", actualizado));
        } catch (IllegalArgumentException e) {
            responderError(response, HttpServletResponse.SC_BAD_REQUEST, "invalid_course", e.getMessage());
        } catch (SQLException e) {
            responderErrorSql(response, e);
        }
    }

    @Override
    protected void doDelete(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int idCurso = obtenerIdCursoDeRuta(request.getPathInfo(), response);
        if (idCurso < 1 || !requiereAdministrador(request, response)) {
            return;
        }

        try {
            if (!catalogoDAO.eliminarCurso(idCurso)) {
                responderError(response, HttpServletResponse.SC_NOT_FOUND,
                        "not_found", "No se encontró el curso.");
                return;
            }
            response.setStatus(HttpServletResponse.SC_NO_CONTENT);
            response.setHeader("Cache-Control", "no-store");
        } catch (SQLException e) {
            responderErrorSql(response, e);
        }
    }

    private void responderEstado(HttpServletResponse response) throws IOException {
        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement("SELECT 1");
             ResultSet result = statement.executeQuery()) {
            result.next();
            responderJson(response, HttpServletResponse.SC_OK,
                    Map.of("status", "ok", "database", "connected", "apiVersion", "v1"));
        } catch (SQLException e) {
            getServletContext().log("La comprobación de salud de la API no pudo conectar con la base de datos.", e);
            responderJson(response, HttpServletResponse.SC_SERVICE_UNAVAILABLE,
                    Map.of("status", "degraded", "database", "unavailable", "apiVersion", "v1"));
        }
    }

    private Usuario obtenerUsuarioAutenticado(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null) {
            return null;
        }
        Object usuario = session.getAttribute("usuarioLogueado");
        return usuario instanceof Usuario ? (Usuario) usuario : null;
    }

    private boolean requiereAdministrador(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        Usuario usuario = obtenerUsuarioAutenticado(request);
        if (usuario == null) {
            responderError(response, HttpServletResponse.SC_UNAUTHORIZED,
                    "unauthorized", "Inicia sesión para realizar esta operación.");
            return false;
        }
        if (usuario.getIdRol() != 1) {
            responderError(response, HttpServletResponse.SC_FORBIDDEN,
                    "forbidden", "Solo un administrador puede modificar cursos.");
            return false;
        }
        return true;
    }

    private int obtenerIdCursoDeRuta(String path, HttpServletResponse response) throws IOException {
        if (path == null || !path.startsWith("/cursos/")) {
            responderError(response, HttpServletResponse.SC_NOT_FOUND,
                    "not_found", "No se encontró el endpoint solicitado.");
            return -1;
        }
        return leerIdCurso(path.substring("/cursos/".length()), response);
    }

    private int leerIdCurso(String valor, HttpServletResponse response) throws IOException {
        try {
            int idCurso = Integer.parseInt(valor);
            if (idCurso < 1) {
                throw new NumberFormatException();
            }
            return idCurso;
        } catch (NumberFormatException e) {
            responderError(response, HttpServletResponse.SC_BAD_REQUEST,
                    "invalid_id", "El identificador del curso debe ser un entero positivo.");
            return -1;
        }
    }

    private JsonObject leerObjetoJson(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String contentType = request.getContentType();
        if (contentType == null
                || !"application/json".equalsIgnoreCase(contentType.split(";", 2)[0].trim())) {
            responderError(response, HttpServletResponse.SC_UNSUPPORTED_MEDIA_TYPE,
                    "unsupported_media_type", "Envía el cuerpo como application/json.");
            return null;
        }

        byte[] bytes = request.getInputStream().readNBytes(TAMANO_MAXIMO_JSON + 1);
        if (bytes.length > TAMANO_MAXIMO_JSON) {
            responderError(response, 413, "payload_too_large", "El cuerpo supera el límite de 16 KB.");
            return null;
        }

        try {
            JsonElement json = JsonParser.parseString(new String(bytes, StandardCharsets.UTF_8));
            if (!json.isJsonObject()) {
                throw new IllegalArgumentException("El cuerpo debe ser un objeto JSON.");
            }
            JsonObject object = json.getAsJsonObject();
            for (String field : object.keySet()) {
                if (!CAMPOS_CURSO.contains(field)) {
                    throw new IllegalArgumentException("El campo '" + field + "' no está permitido.");
                }
            }
            return object;
        } catch (JsonParseException e) {
            responderError(response, HttpServletResponse.SC_BAD_REQUEST,
                    "invalid_json", "El cuerpo no contiene JSON válido.");
            return null;
        } catch (IllegalArgumentException e) {
            responderError(response, HttpServletResponse.SC_BAD_REQUEST, "invalid_course", e.getMessage());
            return null;
        }
    }

    private CursoEntrada leerCurso(JsonObject body) {
        String titulo = leerTexto(body, "titulo", true);
        String descripcion = leerTexto(body, "descripcion", false);
        String instructor = leerTexto(body, "instructor", false);
        int duracionHoras = leerEnteroPositivo(body, "duracionHoras", true, 0);
        int cupoMaximo = leerEnteroPositivo(body, "cupoMaximo", false, 50);
        String fechaInicio = leerFecha(body, "fechaInicio");
        String fechaFin = leerFecha(body, "fechaFin");

        if (LocalDate.parse(fechaFin).isBefore(LocalDate.parse(fechaInicio))) {
            throw new IllegalArgumentException("fechaFin no puede ser anterior a fechaInicio.");
        }
        return new CursoEntrada(titulo, descripcion, instructor, duracionHoras,
                cupoMaximo, fechaInicio, fechaFin);
    }

    private String leerTexto(JsonObject body, String nombre, boolean obligatorio) {
        JsonElement element = body.get(nombre);
        if (element == null || element.isJsonNull()) {
            if (obligatorio) {
                throw new IllegalArgumentException("El campo '" + nombre + "' es obligatorio.");
            }
            return null;
        }
        if (!element.isJsonPrimitive() || !element.getAsJsonPrimitive().isString()) {
            throw new IllegalArgumentException("El campo '" + nombre + "' debe ser texto.");
        }

        String value = element.getAsString().trim();
        if (obligatorio && value.isEmpty()) {
            throw new IllegalArgumentException("El campo '" + nombre + "' no puede estar vacío.");
        }
        return value.isEmpty() ? null : value;
    }

    private int leerEnteroPositivo(JsonObject body, String nombre, boolean obligatorio, int predeterminado) {
        JsonElement element = body.get(nombre);
        if (element == null || element.isJsonNull()) {
            if (obligatorio) {
                throw new IllegalArgumentException("El campo '" + nombre + "' es obligatorio.");
            }
            return predeterminado;
        }
        if (!element.isJsonPrimitive() || !element.getAsJsonPrimitive().isNumber()) {
            throw new IllegalArgumentException("El campo '" + nombre + "' debe ser un entero positivo.");
        }

        JsonPrimitive primitive = element.getAsJsonPrimitive();
        String value = primitive.getAsString();
        if (!value.matches("[0-9]+")) {
            throw new IllegalArgumentException("El campo '" + nombre + "' debe ser un entero positivo.");
        }
        try {
            int number = Integer.parseInt(value);
            if (number < 1) {
                throw new IllegalArgumentException("El campo '" + nombre + "' debe ser mayor que cero.");
            }
            return number;
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("El campo '" + nombre + "' está fuera del rango permitido.");
        }
    }

    private String leerFecha(JsonObject body, String nombre) {
        String value = leerTexto(body, nombre, true);
        try {
            LocalDate.parse(value);
            return value;
        } catch (DateTimeParseException e) {
            throw new IllegalArgumentException("El campo '" + nombre + "' debe usar el formato YYYY-MM-DD.");
        }
    }

    private void responderMetodoNoPermitido(HttpServletResponse response) throws IOException {
        response.setHeader("Allow", "GET, POST, PUT, DELETE");
        responderError(response, HttpServletResponse.SC_METHOD_NOT_ALLOWED,
                "method_not_allowed", "El método HTTP no está permitido para este endpoint.");
    }

    private void responderErrorSql(HttpServletResponse response, SQLException exception) throws IOException {
        String state = exception.getSQLState();
        if (state != null && state.startsWith("23")) {
            responderError(response, HttpServletResponse.SC_CONFLICT,
                    "conflict", "No se puede completar la operación por relaciones o restricciones existentes.");
        } else if (state != null && state.startsWith("22")) {
            responderError(response, HttpServletResponse.SC_BAD_REQUEST,
                    "invalid_course", "Los datos del curso no cumplen las restricciones de la base de datos.");
        } else {
            getServletContext().log("Error ejecutando una operación de cursos en la API.", exception);
            responderError(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "internal_error", "No se pudo completar la operación.");
        }
    }

    private void responderError(HttpServletResponse response, int status, String code, String message)
            throws IOException {
        responderJson(response, status, Map.of("error", Map.of("code", code, "message", message)));
    }

    private void responderJson(HttpServletResponse response, int status, Object value) throws IOException {
        response.setStatus(status);
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json");
        response.setHeader("Cache-Control", "no-store");
        response.setHeader("X-Content-Type-Options", "nosniff");
        JSON.toJson(value, response.getWriter());
    }

    private static final class CursoEntrada {
        private final String titulo;
        private final String descripcion;
        private final String instructor;
        private final int duracionHoras;
        private final int cupoMaximo;
        private final String fechaInicio;
        private final String fechaFin;

        private CursoEntrada(String titulo, String descripcion, String instructor,
                int duracionHoras, int cupoMaximo, String fechaInicio, String fechaFin) {
            this.titulo = titulo;
            this.descripcion = descripcion;
            this.instructor = instructor;
            this.duracionHoras = duracionHoras;
            this.cupoMaximo = cupoMaximo;
            this.fechaInicio = fechaInicio;
            this.fechaFin = fechaFin;
        }
    }
}
