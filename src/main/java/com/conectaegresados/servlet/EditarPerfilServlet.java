/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/JSP_Servlet/Servlet.java to edit this template
 */
package com.conectaegresados.servlet;

import com.conectaegresados.dao.DatabaseConnection;
import com.conectaegresados.model.Usuario;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Set;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/editar_perfil")
public class EditarPerfilServlet extends HttpServlet {

    private static final Set<String> SITUACIONES_EGRESADO = Set.of(
            "trabaja", "estudia", "practicas", "sin_trabajo", "sin_actualizar");

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
        
        if (usuario == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        int idUsuario = usuario.getIdUsuario();
        String telefono = request.getParameter("telefono");
        telefono = telefono != null ? telefono.trim() : null;
        if (telefono != null && !telefono.isEmpty() && !telefono.matches("[0-9]{9}")) {
            session.setAttribute("mensaje", "❌ El teléfono peruano debe contener exactamente 9 dígitos");
            response.sendRedirect("editar_perfil.jsp");
            return;
        }
        telefono = telefono == null || telefono.isEmpty() ? null : "+51" + telefono;
        String ciudadPais = request.getParameter("ciudad_pais");
        String carreraSeleccionada = request.getParameter("carrera");
        String carrera = "Otra".equals(carreraSeleccionada)
                ? request.getParameter("carrera_personalizada")
                : carreraSeleccionada;
        carrera = carrera != null ? carrera.trim() : null;
        if ("Otra".equals(carreraSeleccionada) && (carrera == null || carrera.isEmpty())) {
            session.setAttribute("mensaje", "❌ Escribe tu carrera para usar la opción Otra");
            response.sendRedirect("editar_perfil.jsp");
            return;
        }
        String anioEgresoStr = request.getParameter("anio_egreso");
        String linkedin = request.getParameter("linkedin");
        String biografia = request.getParameter("biografia");
        String situacionActual = request.getParameter("situacion_actual");
        if (situacionActual == null || !SITUACIONES_EGRESADO.contains(situacionActual)) {
            session.setAttribute("mensaje", "❌ Selecciona una situación actual válida");
            response.sendRedirect("editar_perfil.jsp");
            return;
        }
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            
            // 1. Actualizar datos básicos del usuario
            try (PreparedStatement pstmt = conn.prepareStatement(
                "UPDATE usuario SET telefono = ?, ciudad_pais = ? WHERE id_usuario = ?")) {
                pstmt.setString(1, telefono);
                pstmt.setString(2, ciudadPais);
                pstmt.setInt(3, idUsuario);
                pstmt.executeUpdate();
            }
            
            // Actualizar en el objeto de sesión también
            usuario.setTelefono(telefono);
            usuario.setCiudadPais(ciudadPais);
            
            // 2. Actualizar o insertar perfil de egresado
            int anioEgreso = 0;
            try {
                if (anioEgresoStr != null && !anioEgresoStr.isEmpty()) {
                    anioEgreso = Integer.parseInt(anioEgresoStr);
                }
            } catch (NumberFormatException e) {
                anioEgreso = 0;
            }
            
            // Verificar si ya existe perfil
            boolean existePerfil = false;
            try (PreparedStatement pstmt = conn.prepareStatement(
                "SELECT id_perfil FROM perfil_egresado WHERE id_usuario = ?")) {
                pstmt.setInt(1, idUsuario);
                ResultSet rs = pstmt.executeQuery();
                existePerfil = rs.next();
            }
            
            if (existePerfil) {
                try (PreparedStatement pstmt = conn.prepareStatement(
                    "UPDATE perfil_egresado SET carrera = ?, anio_egreso = ?, linkedin = ?, biografia = ?, " +
                    "situacion_actual = ? WHERE id_usuario = ?")) {
                    pstmt.setString(1, carrera);
                    if (anioEgreso > 0) pstmt.setInt(2, anioEgreso); else pstmt.setNull(2, java.sql.Types.INTEGER);
                    pstmt.setString(3, linkedin);
                    pstmt.setString(4, biografia);
                    pstmt.setString(5, situacionActual);
                    pstmt.setInt(6, idUsuario);
                    pstmt.executeUpdate();
                }
            } else {
                try (PreparedStatement pstmt = conn.prepareStatement(
                    "INSERT INTO perfil_egresado (id_usuario, carrera, anio_egreso, linkedin, biografia, situacion_actual) " +
                    "VALUES (?, ?, ?, ?, ?, ?)")) {
                    pstmt.setInt(1, idUsuario);
                    pstmt.setString(2, carrera);
                    if (anioEgreso > 0) pstmt.setInt(3, anioEgreso); else pstmt.setNull(3, java.sql.Types.INTEGER);
                    pstmt.setString(4, linkedin);
                    pstmt.setString(5, biografia);
                    pstmt.setString(6, situacionActual);
                    pstmt.executeUpdate();
                }
            }
            
            session.setAttribute("mensaje", "✅ Perfil actualizado correctamente");
            response.sendRedirect("editar_perfil.jsp");
            
        } catch (Exception e) {
            getServletContext().log("No se pudo actualizar el perfil del egresado.", e);
            session.setAttribute("mensaje", "❌ No se pudo actualizar el perfil. Inténtalo nuevamente.");
            response.sendRedirect("editar_perfil.jsp");
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("editar_perfil.jsp").forward(request, response);
    }
}