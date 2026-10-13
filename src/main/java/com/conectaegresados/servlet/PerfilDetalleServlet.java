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
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/perfil_detalle")
public class PerfilDetalleServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
        if (usuario == null) { response.sendRedirect("login.jsp"); return; }
        
        int idUsuario = usuario.getIdUsuario();
        String tipo = request.getParameter("tipo");
        
        try (Connection conn = DatabaseConnection.getConnection()) {
            
            if ("academica".equals(tipo)) {
                String grado = request.getParameter("grado");
                String institucion = request.getParameter("institucion");
                String anioStr = request.getParameter("anio_graduacion");
                
                try (PreparedStatement pstmt = conn.prepareStatement(
                    "INSERT INTO informacion_academica (id_usuario, grado_obtenido, anio_graduacion, institucion) VALUES (?, ?, ?, ?)")) {
                    pstmt.setInt(1, idUsuario);
                    pstmt.setString(2, grado);
                    if (anioStr != null && !anioStr.isEmpty()) pstmt.setInt(3, Integer.parseInt(anioStr));
                    else pstmt.setNull(3, java.sql.Types.INTEGER);
                    pstmt.setString(4, institucion);
                    pstmt.executeUpdate();
                }
                session.setAttribute("mensaje", "✅ Información académica agregada");
                
            } else if ("laboral".equals(tipo)) {
                String empresa = request.getParameter("empresa");
                String cargo = request.getParameter("cargo");
                String fechaInicio = request.getParameter("fecha_inicio");
                String fechaFin = request.getParameter("fecha_fin");
                String sector = request.getParameter("sector");
                boolean esActual = request.getParameter("es_actual") != null;
                
                try (PreparedStatement pstmt = conn.prepareStatement(
                    "INSERT INTO experiencia_laboral (id_usuario, empresa, cargo, fecha_inicio, fecha_fin, es_actual, sector) VALUES (?, ?, ?, ?, ?, ?, ?)")) {
                    pstmt.setInt(1, idUsuario);
                    pstmt.setString(2, empresa);
                    pstmt.setString(3, cargo);
                    if (fechaInicio != null && !fechaInicio.isEmpty()) pstmt.setDate(4, java.sql.Date.valueOf(fechaInicio));
                    else pstmt.setNull(4, java.sql.Types.DATE);
                    if (fechaFin != null && !fechaFin.isEmpty()) pstmt.setDate(5, java.sql.Date.valueOf(fechaFin));
                    else pstmt.setNull(5, java.sql.Types.DATE);
                    pstmt.setBoolean(6, esActual);
                    pstmt.setString(7, sector);
                    pstmt.executeUpdate();
                }
                session.setAttribute("mensaje", "✅ Experiencia laboral agregada");
                
            } else if ("habilidad".equals(tipo)) {
                String habilidad = request.getParameter("habilidad");
                String tipoHab = request.getParameter("tipo_habilidad");
                int nivel = Integer.parseInt(request.getParameter("nivel"));
                
                int idHabilidad = 0;
                try (PreparedStatement pstmt = conn.prepareStatement(
                    "SELECT id_habilidad FROM catalogo_habilidad WHERE nombre_habilidad = ?")) {
                    pstmt.setString(1, habilidad);
                    ResultSet rs = pstmt.executeQuery();
                    if (rs.next()) {
                        idHabilidad = rs.getInt("id_habilidad");
                    } else {
                        try (PreparedStatement pstmt2 = conn.prepareStatement(
                            "INSERT INTO catalogo_habilidad (nombre_habilidad, tipo) VALUES (?, ?)", PreparedStatement.RETURN_GENERATED_KEYS)) {
                            pstmt2.setString(1, habilidad);
                            pstmt2.setString(2, tipoHab);
                            pstmt2.executeUpdate();
                            ResultSet keys = pstmt2.getGeneratedKeys();
                            if (keys.next()) idHabilidad = keys.getInt(1);
                        }
                    }
                }
                
                try (PreparedStatement pstmt = conn.prepareStatement(
                    "INSERT IGNORE INTO habilidad_egresado (id_usuario, id_habilidad, nivel_dominio) VALUES (?, ?, ?)")) {
                    pstmt.setInt(1, idUsuario);
                    pstmt.setInt(2, idHabilidad);
                    pstmt.setInt(3, nivel);
                    pstmt.executeUpdate();
                }
                session.setAttribute("mensaje", "✅ Habilidad agregada");
            }
            
        } catch (Exception e) {
            session.setAttribute("mensaje", "❌ Error: " + e.getMessage());
        }
        
        response.sendRedirect("editar_perfil.jsp");
    }
}