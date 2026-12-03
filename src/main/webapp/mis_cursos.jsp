<%-- 
    Document   : mis_cursos
    Created on : 25 set. 2026, 9:53:55 p. m.
    Author     : Usuario
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.conectaegresados.model.Usuario"%>
<%@page import="java.sql.*"%>
<%@page import="com.conectaegresados.dao.DatabaseConnection"%>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    if (usuario == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    int idUsuario = usuario.getIdUsuario();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Mis Cursos - ConectaEgresados</title>
    <%@ include file="includes/bootstrap-head.jspf" %>
    
    <!-- Estilos locales MÍNIMOS -->
    <style>
        .mis-cursos-card { border-left: 4px solid #10b981; }
        .mis-cursos-titulo { color: #ffffff; font-size: 18px; font-weight: 700; margin-bottom: 8px; }
        .mis-cursos-dato { color: #cbd5e1; font-size: 14px; margin-bottom: 6px; }
        .mis-cursos-dato strong { color: #6ee7b7; }
        .mis-cursos-vacio { text-align: center; color: #94a3b8; padding: 40px 20px; font-size: 15px; }
        .mis-cursos-vacio a { color: #6ee7b7; font-weight: 600; }
        .mis-cursos-estado { font-weight: 600; text-transform: uppercase; font-size: 12px; }
    </style>
</head>
<body class="body">
    <jsp:include page="sidebar.jsp" />
    
    <div class="content" style="max-width: 950px;">
        <!-- Título estilo welcome -->
        <div class="dir-greeting">📚 Mi Progreso</div>
        <h1 class="dir-titulo">Mis Cursos Inscritos</h1>
        <p style="color:#cbd5e1; margin-bottom:25px; font-size:15px;">Revisa el avance de tus cursos de capacitación</p>
        
        <%
            try (Connection conn = DatabaseConnection.getConnection();
                 PreparedStatement pstmt = conn.prepareStatement(
                    "SELECT c.titulo, c.descripcion, i.estado, i.progreso, i.fecha_inscripcion " +
                    "FROM inscripcion i JOIN curso c ON i.id_curso = c.id_curso " +
                    "WHERE i.id_usuario = ? ORDER BY i.fecha_inscripcion DESC")) {
                pstmt.setInt(1, idUsuario);
                ResultSet rs = pstmt.executeQuery();
                boolean hayCursos = false;
                while (rs.next()) {
                    hayCursos = true;
                    String titulo = rs.getString("titulo");
                    String estado = rs.getString("estado");
                    int progreso = rs.getInt("progreso");
                    String fechaInsc = rs.getString("fecha_inscripcion");
        %>
                    <div class="card mis-cursos-card">
                        <div class="mis-cursos-titulo"><%= titulo %></div>
                        <p class="mis-cursos-dato">📅 Inscrito el: <%= fechaInsc %></p>
                        <p class="mis-cursos-dato"><strong>Estado:</strong> 
                            <span class="mis-cursos-estado" style="color: <%= estado.equals("finalizado") ? "#6ee7b7" : "#fbbf24" %>;">
                                <%= estado.toUpperCase() %>
                            </span>
                        </p>
                        <p class="mis-cursos-dato"><strong>Progreso:</strong> <%= progreso %>%</p>
                        <div class="progress-bar">
                            <div class="progress-fill" style="width: <%= progreso %>%;"></div>
                        </div>
                    </div>
        <%
                }
                if (!hayCursos) {
                    out.println("<div class='card mis-cursos-vacio'>Aún no estás inscrito en ningún curso. <a href='cursos.jsp'>Ver cursos disponibles →</a></div>");
                }
            } catch (Exception e) {
                out.println("<div class='card mis-cursos-vacio' style='color:#fca5a5;'>❌ Error: " + e.getMessage() + "</div>");
            }
        %>
    </div>
</body>
</html>