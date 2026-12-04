<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.conectaegresados.model.Usuario"%>
<%@page import="com.conectaegresados.dao.DatabaseConnection"%>
<%@page import="jakarta.servlet.http.HttpServletResponse"%>
<%@page import="java.sql.*"%>
<%!
    private String escaparHtml(String valor) {
        if (valor == null || valor.isEmpty()) {
            return "No registrado";
        }
        return valor.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    private String textoSituacion(String situacion) {
        if (situacion == null) {
            return "Sin actualizar";
        }
        switch (situacion) {
            case "trabaja": return "Trabaja actualmente";
            case "estudia": return "Estudia o lleva cursos";
            case "practicas": return "Realiza prácticas o pasantías";
            case "sin_trabajo": return "No trabaja ni realiza prácticas";
            default: return "Sin actualizar";
        }
    }

    private String claseSituacion(String situacion) {
        if ("trabaja".equals(situacion)) return "trabaja";
        if ("estudia".equals(situacion)) return "estudia";
        if ("practicas".equals(situacion)) return "practicas";
        if ("sin_trabajo".equals(situacion)) return "sin-trabajo";
        return "sin-actualizar";
    }
%>
<%
    Usuario admin = (Usuario) session.getAttribute("usuarioLogueado");
    if (admin == null || admin.getIdRol() != 1) {
        response.sendRedirect("dashboard.jsp");
        return;
    }

    int idEgresado;
    try {
        idEgresado = Integer.parseInt(request.getParameter("id"));
        if (idEgresado < 1) {
            throw new NumberFormatException("ID debe ser positivo");
        }
    } catch (NumberFormatException e) {
        response.sendError(HttpServletResponse.SC_BAD_REQUEST, "El identificador del egresado no es válido.");
        return;
    }

    Connection conn = null;
    String nombres = "";
    String apellidos = "";
    String correo = "";
    String telefono = null;
    String ciudadPais = null;
    String carrera = null;
    String anioEgreso = null;
    String situacion = "sin_actualizar";
    String biografia = null;
    String linkedin = null;
    boolean activo = false;
    int totalCursos = 0;
    int totalEventos = 0;
    int totalPostulaciones = 0;
    boolean encontrado = false;

    try {
        conn = DatabaseConnection.getConnection();
        try (PreparedStatement pstmt = conn.prepareStatement(
                "SELECT u.nombres, u.apellidos, u.correo, u.telefono, u.ciudad_pais, u.activo, " +
                "p.carrera, p.anio_egreso, p.situacion_actual, p.biografia, p.linkedin, " +
                "(SELECT COUNT(*) FROM inscripcion i WHERE i.id_usuario = u.id_usuario) AS total_cursos, " +
                "(SELECT COUNT(*) FROM asistencia a WHERE a.id_usuario = u.id_usuario) AS total_eventos, " +
                "(SELECT COUNT(*) FROM postulacion po WHERE po.id_usuario = u.id_usuario) AS total_postulaciones " +
                "FROM usuario u LEFT JOIN perfil_egresado p ON p.id_usuario = u.id_usuario " +
                "WHERE u.id_usuario = ? AND u.id_rol = 2")) {
            pstmt.setInt(1, idEgresado);
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    encontrado = true;
                    nombres = rs.getString("nombres");
                    apellidos = rs.getString("apellidos");
                    correo = rs.getString("correo");
                    telefono = rs.getString("telefono");
                    ciudadPais = rs.getString("ciudad_pais");
                    activo = rs.getBoolean("activo");
                    carrera = rs.getString("carrera");
                    int anio = rs.getInt("anio_egreso");
                    anioEgreso = rs.wasNull() ? null : Integer.toString(anio);
                    situacion = rs.getString("situacion_actual");
                    biografia = rs.getString("biografia");
                    linkedin = rs.getString("linkedin");
                    totalCursos = rs.getInt("total_cursos");
                    totalEventos = rs.getInt("total_eventos");
                    totalPostulaciones = rs.getInt("total_postulaciones");
                }
            }
        }
    } catch (SQLException e) {
        application.log("No se pudo cargar el perfil administrativo del egresado.", e);
        if (conn != null) {
            try {
                conn.close();
            } catch (SQLException closeError) {
                application.log("No se pudo cerrar la conexión del perfil administrativo.", closeError);
            }
        }
        response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                "No se pudo cargar la información del egresado.");
        return;
    }

    if (!encontrado) {
        try {
            conn.close();
        } catch (SQLException e) {
            application.log("No se pudo cerrar la conexión del perfil administrativo.", e);
        }
        response.sendError(HttpServletResponse.SC_NOT_FOUND, "No se encontró el egresado solicitado.");
        return;
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Perfil de egresado - ConectaEgresados</title>
    <%@ include file="includes/bootstrap-head.jspf" %>
    <style>
        .admin-profile-content { max-width: 1150px; margin: 0 auto; }
        .admin-profile-card { background: rgba(15, 23, 42, .78); border: 1px solid rgba(148, 163, 184, .2); }
        .admin-profile-title { color: #fff; margin-bottom: 8px; }
        .admin-profile-subtitle { color: #cbd5e1; margin-bottom: 24px; }
        .admin-section-title { color: #6ee7b7; font-size: 19px; margin-bottom: 18px; }
        .admin-data-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(210px, 1fr)); gap: 14px; }
        .admin-data-item { color: #cbd5e1; overflow-wrap: anywhere; }
        .admin-data-item strong { display: block; color: #6ee7b7; margin-bottom: 4px; }
        .admin-summary-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(170px, 1fr)); gap: 14px; margin: 20px 0; }
        .admin-summary { text-align: center; }
        .admin-summary strong { display: block; color: #818cf8; font-size: 28px; }
        .admin-summary span { color: #cbd5e1; font-size: 13px; }
        .status-badge { display: inline-block; padding: 8px 14px; border-radius: 999px; font-weight: 700; }
        .status-badge.trabaja { background: #14532d; color: #bbf7d0; }
        .status-badge.estudia { background: #1e3a8a; color: #bfdbfe; }
        .status-badge.practicas { background: #581c87; color: #e9d5ff; }
        .status-badge.sin-trabajo { background: #7c2d12; color: #fed7aa; }
        .status-badge.sin-actualizar { background: #334155; color: #e2e8f0; }
        .admin-profile-table { width: 100%; color: #f1f5f9; background: #111827; border-collapse: collapse; border-radius: 10px; overflow: hidden; }
        .admin-profile-table thead th { padding: 14px 16px; background: #14532d; color: #f0fdf4; border-bottom: 2px solid #34d399; text-align: left; font-size: 13px; font-weight: 700; letter-spacing: .04em; }
        .admin-profile-table tbody tr { background: #172033; }
        .admin-profile-table tbody tr:nth-child(even) { background: #1e293b; }
        .admin-profile-table tbody td { padding: 14px 16px; color: #f1f5f9; border-bottom: 1px solid #475569; text-align: left; font-size: 15px; line-height: 1.5; }
        .admin-profile-table tbody tr:hover td { background: #334155; color: #fff; }
        .admin-profile-table tbody tr:last-child td { border-bottom: 0; }
        .admin-empty { color: #cbd5e1; }
        .admin-progress { width: 100%; height: 8px; border: 0; border-radius: 999px; overflow: hidden; appearance: none; background: #334155; }
        .admin-progress::-webkit-progress-bar { background: #334155; border-radius: 999px; }
        .admin-progress::-webkit-progress-value { background: linear-gradient(90deg, #34d399, #60a5fa); border-radius: 999px; }
        .admin-progress::-moz-progress-bar { background: linear-gradient(90deg, #34d399, #60a5fa); border-radius: 999px; }
        .admin-back { color: #a5b4fc; text-decoration: none; display: inline-block; margin-bottom: 18px; }
        @media (max-width: 640px) {
            .admin-profile-table { display: block; overflow-x: auto; white-space: nowrap; }
        }
    </style>
</head>
<body class="body">
    <jsp:include page="sidebar.jsp" />
    <main class="content admin-profile-content">
        <a class="admin-back" href="admin_usuarios.jsp">← Volver a usuarios</a>
        <div class="dir-greeting">👤 Expediente de egresado</div>
        <h1 class="dir-titulo"><%= escaparHtml(nombres) %> <%= escaparHtml(apellidos) %></h1>
        <p class="admin-profile-subtitle">Información de perfil y actividad registrada en la plataforma.</p>

        <section class="card admin-profile-card">
            <h2 class="admin-section-title">📌 Situación actual declarada</h2>
            <span class="status-badge <%= claseSituacion(situacion) %>"><%= textoSituacion(situacion) %></span>
            <p class="admin-empty" style="margin:12px 0 0;">
                Esta situación fue declarada por el egresado; no se infiere automáticamente de sus cursos o experiencias.
            </p>
        </section>

        <div class="admin-summary-grid">
            <div class="card admin-profile-card admin-summary">
                <strong><%= totalCursos %></strong><span>Inscripciones a cursos</span>
            </div>
            <div class="card admin-profile-card admin-summary">
                <strong><%= totalEventos %></strong><span>Registros a eventos</span>
            </div>
            <div class="card admin-profile-card admin-summary">
                <strong><%= totalPostulaciones %></strong><span>Postulaciones laborales</span>
            </div>
        </div>

        <section class="card admin-profile-card">
            <h2 class="admin-section-title">🪪 Datos del usuario y perfil</h2>
            <div class="admin-data-grid">
                <div class="admin-data-item"><strong>Correo</strong><%= escaparHtml(correo) %></div>
                <div class="admin-data-item"><strong>Teléfono</strong><%= escaparHtml(telefono) %></div>
                <div class="admin-data-item"><strong>Ciudad / país</strong><%= escaparHtml(ciudadPais) %></div>
                <div class="admin-data-item"><strong>Estado de cuenta</strong><%= activo ? "Activa" : "Inactiva" %></div>
                <div class="admin-data-item"><strong>Carrera</strong><%= escaparHtml(carrera) %></div>
                <div class="admin-data-item"><strong>Año de egreso</strong><%= escaparHtml(anioEgreso) %></div>
                <div class="admin-data-item"><strong>LinkedIn</strong><%= escaparHtml(linkedin) %></div>
                <div class="admin-data-item"><strong>Biografía</strong><%= escaparHtml(biografia) %></div>
            </div>
        </section>

        <section class="card admin-profile-card">
            <h2 class="admin-section-title">📚 Cursos inscritos</h2>
            <%
                try (PreparedStatement pstmt = conn.prepareStatement(
                        "SELECT c.titulo, i.estado, i.progreso, i.fecha_inscripcion " +
                        "FROM inscripcion i JOIN curso c ON i.id_curso = c.id_curso " +
                        "WHERE i.id_usuario = ? ORDER BY i.fecha_inscripcion DESC")) {
                    pstmt.setInt(1, idEgresado);
                    try (ResultSet rs = pstmt.executeQuery()) {
                        boolean hayCursos = false;
                        while (rs.next()) {
                            hayCursos = true;
                            String titulo = rs.getString("titulo");
                            String estado = rs.getString("estado");
                            int progreso = rs.getInt("progreso");
                            int progresoSeguro = Math.max(0, Math.min(100, progreso));
            %>
                            <div style="margin-bottom:18px;">
                                <strong style="color:#fff;"><%= escaparHtml(titulo) %></strong>
                                <div class="admin-data-item">Estado: <%= escaparHtml(estado) %> · Progreso: <%= progreso %>% · Inscrito: <%= escaparHtml(rs.getString("fecha_inscripcion")) %></div>
                                <progress class="admin-progress" max="100" value="<%= progresoSeguro %>"
                                          aria-label="Progreso del curso: <%= progresoSeguro %>%"></progress>
                            </div>
            <%
                        }
                        if (!hayCursos) {
            %>
                            <p class="admin-empty">No registra inscripciones a cursos.</p>
            <%
                        }
                    }
                } catch (SQLException e) {
                    application.log("No se pudieron cargar los cursos del egresado.", e);
            %>
                    <p class="admin-empty">No se pudo cargar la información de cursos.</p>
            <%
                }
            %>
        </section>

        <section class="card admin-profile-card">
            <h2 class="admin-section-title">📅 Eventos registrados</h2>
            <div style="overflow-x:auto;">
                <table class="admin-profile-table">
                    <thead><tr><th>Evento</th><th>Fecha</th><th>Modalidad</th><th>Asistencia</th></tr></thead>
                    <tbody>
                    <%
                        try (PreparedStatement pstmt = conn.prepareStatement(
                                "SELECT e.titulo, e.fecha_hora, e.modalidad, a.confirmado, a.fecha_registro " +
                                "FROM asistencia a JOIN evento e ON a.id_evento = e.id_evento " +
                                "WHERE a.id_usuario = ? ORDER BY e.fecha_hora DESC")) {
                            pstmt.setInt(1, idEgresado);
                            try (ResultSet rs = pstmt.executeQuery()) {
                                boolean hayEventos = false;
                                while (rs.next()) {
                                    hayEventos = true;
                    %>
                                    <tr>
                                        <td><%= escaparHtml(rs.getString("titulo")) %></td>
                                        <td><%= escaparHtml(rs.getString("fecha_hora")) %></td>
                                        <td><%= escaparHtml(rs.getString("modalidad")) %></td>
                                        <td><%= rs.getBoolean("confirmado") ? "Confirmada" : "Pendiente" %></td>
                                    </tr>
                    <%
                                }
                                if (!hayEventos) {
                    %>
                                    <tr><td colspan="4" class="admin-empty">No registra eventos.</td></tr>
                    <%
                                }
                            }
                        } catch (SQLException e) {
                            application.log("No se pudieron cargar los eventos del egresado.", e);
                    %>
                            <tr><td colspan="4" class="admin-empty">No se pudo cargar la información de eventos.</td></tr>
                    <%
                        }
                    %>
                    </tbody>
                </table>
            </div>
        </section>

        <section class="card admin-profile-card">
            <h2 class="admin-section-title">💼 Postulaciones laborales</h2>
            <div style="overflow-x:auto;">
                <table class="admin-profile-table">
                    <thead><tr><th>Puesto</th><th>Empresa</th><th>Estado</th><th>Fecha</th></tr></thead>
                    <tbody>
                    <%
                        try (PreparedStatement pstmt = conn.prepareStatement(
                                "SELECT o.titulo, o.empresa, p.estado, p.fecha_postulacion " +
                                "FROM postulacion p JOIN oferta_laboral o ON p.id_oferta = o.id_oferta " +
                                "WHERE p.id_usuario = ? ORDER BY p.fecha_postulacion DESC")) {
                            pstmt.setInt(1, idEgresado);
                            try (ResultSet rs = pstmt.executeQuery()) {
                                boolean hayPostulaciones = false;
                                while (rs.next()) {
                                    hayPostulaciones = true;
                    %>
                                    <tr>
                                        <td><%= escaparHtml(rs.getString("titulo")) %></td>
                                        <td><%= escaparHtml(rs.getString("empresa")) %></td>
                                        <td><%= escaparHtml(rs.getString("estado")) %></td>
                                        <td><%= escaparHtml(rs.getString("fecha_postulacion")) %></td>
                                    </tr>
                    <%
                                }
                                if (!hayPostulaciones) {
                    %>
                                    <tr><td colspan="4" class="admin-empty">No registra postulaciones laborales.</td></tr>
                    <%
                                }
                            }
                        } catch (SQLException e) {
                            application.log("No se pudieron cargar las postulaciones del egresado.", e);
                    %>
                            <tr><td colspan="4" class="admin-empty">No se pudo cargar la información de postulaciones.</td></tr>
                    <%
                        }
                    %>
                    </tbody>
                </table>
            </div>
        </section>

        <section class="card admin-profile-card">
            <h2 class="admin-section-title">🎓 Información académica</h2>
            <%
                try (PreparedStatement pstmt = conn.prepareStatement(
                        "SELECT grado_obtenido, institucion, anio_graduacion " +
                        "FROM informacion_academica WHERE id_usuario = ? ORDER BY anio_graduacion DESC")) {
                    pstmt.setInt(1, idEgresado);
                    try (ResultSet rs = pstmt.executeQuery()) {
                        boolean hayAcademica = false;
                        while (rs.next()) {
                            hayAcademica = true;
            %>
                            <div class="admin-data-item" style="margin-bottom:12px;">
                                <strong><%= escaparHtml(rs.getString("grado_obtenido")) %></strong>
                                <%= escaparHtml(rs.getString("institucion")) %> · <%= escaparHtml(rs.getString("anio_graduacion")) %>
                            </div>
            <%
                        }
                        if (!hayAcademica) {
            %>
                            <p class="admin-empty">No registra información académica adicional.</p>
            <%
                        }
                    }
                } catch (SQLException e) {
                    application.log("No se pudo cargar la información académica del egresado.", e);
            %>
                    <p class="admin-empty">No se pudo cargar la información académica.</p>
            <%
                }
            %>
        </section>

        <section class="card admin-profile-card">
            <h2 class="admin-section-title">💼 Experiencia laboral registrada</h2>
            <%
                try (PreparedStatement pstmt = conn.prepareStatement(
                        "SELECT empresa, cargo, fecha_inicio, fecha_fin, es_actual, sector " +
                        "FROM experiencia_laboral WHERE id_usuario = ? ORDER BY fecha_inicio DESC")) {
                    pstmt.setInt(1, idEgresado);
                    try (ResultSet rs = pstmt.executeQuery()) {
                        boolean hayExperiencia = false;
                        while (rs.next()) {
                            hayExperiencia = true;
                            String fechaFin = rs.getString("fecha_fin");
            %>
                            <div class="admin-data-item" style="margin-bottom:14px;">
                                <strong><%= escaparHtml(rs.getString("cargo")) %> · <%= escaparHtml(rs.getString("empresa")) %></strong>
                                <%= escaparHtml(rs.getString("sector")) %> ·
                                <%= escaparHtml(rs.getString("fecha_inicio")) %> a
                                <%= rs.getBoolean("es_actual") ? "Actualmente" : escaparHtml(fechaFin) %>
                            </div>
            <%
                        }
                        if (!hayExperiencia) {
            %>
                            <p class="admin-empty">No registra experiencia laboral.</p>
            <%
                        }
                    }
                } catch (SQLException e) {
                    application.log("No se pudo cargar la experiencia laboral del egresado.", e);
            %>
                    <p class="admin-empty">No se pudo cargar la experiencia laboral.</p>
            <%
                }
            %>
        </section>

        <section class="card admin-profile-card">
            <h2 class="admin-section-title">⚡ Habilidades</h2>
            <%
                try (PreparedStatement pstmt = conn.prepareStatement(
                        "SELECT ch.nombre_habilidad, ch.tipo, he.nivel_dominio " +
                        "FROM habilidad_egresado he JOIN catalogo_habilidad ch ON he.id_habilidad = ch.id_habilidad " +
                        "WHERE he.id_usuario = ? ORDER BY ch.nombre_habilidad")) {
                    pstmt.setInt(1, idEgresado);
                    try (ResultSet rs = pstmt.executeQuery()) {
                        boolean hayHabilidades = false;
                        while (rs.next()) {
                            hayHabilidades = true;
            %>
                            <span class="badge egresado" style="margin:0 6px 8px 0;">
                                <%= escaparHtml(rs.getString("nombre_habilidad")) %> ·
                                <%= escaparHtml(rs.getString("tipo")) %> · <%= rs.getInt("nivel_dominio") %>%
                            </span>
            <%
                        }
                        if (!hayHabilidades) {
            %>
                            <p class="admin-empty">No registra habilidades.</p>
            <%
                        }
                    }
                } catch (SQLException e) {
                    application.log("No se pudieron cargar las habilidades del egresado.", e);
            %>
                    <p class="admin-empty">No se pudo cargar la información de habilidades.</p>
            <%
                }
            %>
        </section>
    </main>
    <%
        try {
            conn.close();
        } catch (SQLException e) {
            application.log("No se pudo cerrar la conexión del perfil administrativo.", e);
        }
    %>
</body>
</html>
