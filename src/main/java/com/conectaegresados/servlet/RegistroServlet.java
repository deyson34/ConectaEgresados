/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package com.conectaegresados.servlet;

import com.conectaegresados.dao.DatabaseConnection;
import com.conectaegresados.util.PasswordHasher;
import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/registro")
public class RegistroServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // 1. Obtener datos del formulario
        String dniCe = request.getParameter("dni_ce");
        dniCe = dniCe != null ? dniCe.trim() : null;
        String nombres = request.getParameter("nombres");
        nombres = nombres != null ? nombres.trim() : null;
        String apellidos = request.getParameter("apellidos");
        apellidos = apellidos != null ? apellidos.trim() : null;
        String correo = request.getParameter("correo");
        correo = correo != null ? correo.trim() : null;
        String telefono = request.getParameter("telefono");
        telefono = telefono != null ? telefono.trim() : null;
        String fechaNacimiento = request.getParameter("fecha_nacimiento");
        fechaNacimiento = fechaNacimiento != null ? fechaNacimiento.trim() : null;
        String ciudadPais = request.getParameter("ciudad_pais");
        ciudadPais = ciudadPais != null ? ciudadPais.trim() : null;
        String contrasena = request.getParameter("contrasena");
        String confirmarContrasena = request.getParameter("confirmar_contrasena");

        if (dniCe == null || !dniCe.matches("[0-9]{8}")) {
            mostrarErrorRegistro(request, response, "❌ El DNI debe tener exactamente 8 dígitos numéricos");
            return;
        }

        if (!esNombreValido(nombres) || !esNombreValido(apellidos)) {
            mostrarErrorRegistro(request, response,
                    "❌ Nombres y apellidos deben contener solo letras y separadores válidos");
            return;
        }

        if (!esCorreoValido(correo)) {
            mostrarErrorRegistro(request, response,
                    "❌ Ingresa un correo válido con un dominio correcto, por ejemplo nombre@gmail.com");
            return;
        }

        if (telefono != null && !telefono.isEmpty() && !telefono.matches("[0-9]{9}")) {
            mostrarErrorRegistro(request, response,
                    "❌ El teléfono peruano debe contener exactamente 9 dígitos");
            return;
        }

        if (ciudadPais != null && !ciudadPais.isEmpty() && !esCiudadPaisValido(ciudadPais)) {
            mostrarErrorRegistro(request, response,
                    "❌ La ciudad o país contiene caracteres no permitidos");
            return;
        }

        if (fechaNacimiento != null && !fechaNacimiento.isEmpty()) {
            try {
                if (LocalDate.parse(fechaNacimiento).isAfter(LocalDate.now())) {
                    mostrarErrorRegistro(request, response,
                            "❌ La fecha de nacimiento no puede ser futura");
                    return;
                }
            } catch (DateTimeParseException e) {
                mostrarErrorRegistro(request, response, "❌ La fecha de nacimiento no es válida");
                return;
            }
        }

        if (contrasena == null || contrasena.length() < 10 || contrasena.length() > 128) {
            mostrarErrorRegistro(request, response,
                    "❌ La contraseña debe tener entre 10 y 128 caracteres");
            return;
        }
        
        if (confirmarContrasena == null || !contrasena.equals(confirmarContrasena)) {
            mostrarErrorRegistro(request, response, "❌ Las contraseñas no coinciden");
            return;
        }
        
        // Insertar en la base de datos
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(
                "INSERT INTO usuario (dni_ce, nombres, apellidos, correo, contrasena, telefono, fecha_nacimiento, ciudad_pais, id_rol) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 2)")) {
            
            pstmt.setString(1, dniCe);
            pstmt.setString(2, nombres);
            pstmt.setString(3, apellidos);
            pstmt.setString(4, correo);
            pstmt.setString(5, PasswordHasher.hash(contrasena));
            pstmt.setString(6, telefono == null || telefono.isEmpty() ? null : "+51" + telefono);
            
            if (fechaNacimiento != null && !fechaNacimiento.isEmpty()) {
                pstmt.setDate(7, java.sql.Date.valueOf(fechaNacimiento));
            } else {
                pstmt.setNull(7, java.sql.Types.DATE);
            }
            
            pstmt.setString(8, ciudadPais);
            
            int filasInsertadas = pstmt.executeUpdate();
            
            if (filasInsertadas > 0) {
                // ✅ ÉXITO
                request.setAttribute("exito", "✅ ¡Registro exitoso! Ahora puedes iniciar sesión");
                request.getRequestDispatcher("login.jsp").forward(request, response);
            } else {
                request.setAttribute("error", "❌ No se pudo completar el registro");
                request.getRequestDispatcher("registro.jsp").forward(request, response);
            }
            
        } catch (Exception e) {
            // Manejar error de DNI o correo duplicado
            if (e.getMessage() != null && e.getMessage().contains("Duplicate")) {
                request.setAttribute("error", "❌ El DNI o correo ya están registrados");
            } else {
                request.setAttribute("error", "❌ Error: " + e.getMessage());
            }
            request.getRequestDispatcher("registro.jsp").forward(request, response);
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("registro.jsp").forward(request, response);
    }

    private void mostrarErrorRegistro(HttpServletRequest request, HttpServletResponse response, String mensaje)
            throws ServletException, IOException {
        request.setAttribute("error", mensaje);
        request.getRequestDispatcher("registro.jsp").forward(request, response);
    }

    private boolean esNombreValido(String valor) {
        return valor != null && valor.length() >= 2 && valor.length() <= 80
                && valor.matches("[\\p{L}\\p{M}]+(?:[ '\\x{2019}-][\\p{L}\\p{M}]+)*");
    }

    private boolean esCorreoValido(String correo) {
        if (correo == null || correo.length() > 254) {
            return false;
        }

        int arroba = correo.indexOf('@');
        if (arroba < 1 || arroba != correo.lastIndexOf('@') || arroba > 64) {
            return false;
        }

        String usuario = correo.substring(0, arroba);
        String dominio = correo.substring(arroba + 1);
        if (usuario.startsWith(".") || usuario.endsWith(".") || usuario.contains("..")
                || !usuario.matches("[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+")) {
            return false;
        }

        String[] etiquetas = dominio.split("\\.", -1);
        if (etiquetas.length < 2 || etiquetas[etiquetas.length - 1].length() < 2) {
            return false;
        }

        for (String etiqueta : etiquetas) {
            if (etiqueta.isEmpty() || etiqueta.length() > 63
                    || !etiqueta.matches("[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?")) {
                return false;
            }
        }
        return etiquetas[etiquetas.length - 1].matches("(?=.*[A-Za-z])[A-Za-z0-9-]+");
    }

    private boolean esCiudadPaisValido(String valor) {
        if (valor.length() > 100) {
            return false;
        }

        boolean contieneLetra = false;
        for (int indice = 0; indice < valor.length();) {
            int caracter = valor.codePointAt(indice);
            int tipo = Character.getType(caracter);
            if (Character.isLetter(caracter)) {
                contieneLetra = true;
            } else if (tipo == Character.NON_SPACING_MARK
                    || tipo == Character.COMBINING_SPACING_MARK
                    || tipo == Character.ENCLOSING_MARK
                    || Character.isWhitespace(caracter)
                    || ",.'’()/-".indexOf(caracter) >= 0) {
                // Separadores válidos en nombres de ciudades y países.
            } else {
                return false;
            }
            indice += Character.charCount(caracter);
        }
        return contieneLetra;
    }
}