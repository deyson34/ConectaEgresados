<%-- 
    Document   : mis_postulaciones
    Created on : 25 set. 2026, 10:10:16 p. m.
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
    <title>Mis Postulaciones - ConectaEgresados</title>
    <%@ include file="includes/bootstrap-head.jspf" %>
    
    <style>
        .post-card { border-left: 4px solid #f59e0b; }
        .post-titulo { color: #ffffff; font-size: 18px; font-weight: 700; margin-bottom: 8px; }
        .post-fecha { color: #94a3b8; font-size: 14px; margin-bottom: 12px; }
        .post-estado { font-weight: 600; font-size: 14px; }
        .post-vacio { text-align: center; color: #94a3b8; padding: 40px 20px; font-size: 15px; }
        .post-vacio a { color: #fcd34d; font-weight: 600; text-decoration: none; }
        .post-vacio a:hover { text-decoration: underline; }
    </style>
</head>
<body class="body">
    <jsp:include page="sidebar.jsp" />
    
    <div class="content" style="max-width: 900px;">
        <div class="dir-greeting">📨 Seguimiento</div>
        <h1 class="dir-titulo">Mis Postulaciones Laborales</h1>
        <p style="color:#cbd5e1; margin-bottom:25px; font-size:15px;">Revisa el estado de tus aplicaciones a ofertas</p>
        
        <%
            try (Connection conn = DatabaseConnection.getConnection();
                 PreparedStatement pstmt = conn.prepareStatement(
                    "SELECT o.titulo, o.empresa, p.estado, p.fecha_postulacion " +
                    "FROM postulacion p JOIN oferta_laboral o ON p.id_oferta = o.id_oferta " +
                    "WHERE p.id_usuario = ? ORDER BY p.fecha_postulacion DESC")) {
                pstmt.setInt(1, idUsuario);
                ResultSet rs = pstmt.executeQuery();
                boolean hayPostulaciones = false;
                while (rs.next()) {
                    hayPostulaciones = true;
                    String titulo = rs.getString("titulo");
                    String empresa = rs.getString("empresa");
                    String estado = rs.getString("estado");
                    String fechaPost = rs.getString("fecha_postulacion");
                    
                    String colorEstado = "#fbbf24"; // pendiente - ámbar
                    if (estado.equals("aceptado")) colorEstado = "#6ee7b7";
                    else if (estado.equals("rechazado")) colorEstado = "#fca5a5";
        %>
                    <div class="card post-card">
                        <h3 class="post-titulo"><%= titulo %> - <%= empresa %></h3>
                        <p class="post-fecha">📅 Postulado el: <%= fechaPost %></p>
                        <p class="post-estado">
                            <strong style="color:#cbd5e1;">Estado:</strong> 
                            <span style="color: <%= colorEstado %>;"><%= estado.toUpperCase() %></span>
                        </p>
                    </div>
        <%
                }
                if (!hayPostulaciones) {
                    out.println("<div class='card post-vacio'>Aún no te has postulado a ninguna oferta. <a href='ofertas.jsp'>Ver ofertas disponibles →</a></div>");
                }
            } catch (Exception e) {
                out.println("<div class='card post-vacio' style='color:#fca5a5;'>❌ Error: " + e.getMessage() + "</div>");
            }
        %>
    </div>
</body>
</html>