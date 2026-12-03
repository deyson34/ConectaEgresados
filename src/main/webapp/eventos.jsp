<%-- 
    Document   : eventos
    Created on : 25 set. 2026, 10:27:32 p. m.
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
    boolean esAdmin = (usuario.getIdRol() == 1);
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Eventos - ConectaEgresados</title>
    <%@ include file="includes/bootstrap-head.jspf" %>
    
    <style>
        .ev-card { border-left: 4px solid #2dd4bf; }
        .ev-titulo { color: #ffffff; font-size: 18px; font-weight: 700; margin-bottom: 8px; }
        .ev-desc { color: #cbd5e1; font-size: 14px; margin-bottom: 12px; line-height: 1.5; }
        .ev-badge { background: rgba(45,212,191,0.15); color: #5eead4; padding: 5px 12px; border-radius: 999px; font-size: 12px; margin-right: 6px; display: inline-block; margin-bottom: 6px; }
        .ev-badge.virtual { background: rgba(96,165,250,0.15); color: #93c5fd; }
        .ev-badge.presencial { background: rgba(16,185,129,0.15); color: #6ee7b7; }
        .ev-vacio { text-align: center; color: #94a3b8; padding: 40px 20px; font-size: 15px; }
        .btn-registrar { background: #2dd4bf; color: #052e26; padding: 8px 20px; border-radius: 999px; font-size: 14px; font-weight: 600; text-decoration: none; display: inline-block; border: none; cursor: pointer; transition: background 0.2s, transform 0.2s; }
        .btn-registrar:hover { background: #99f6e4; transform: translateY(-1px); text-decoration: none; color: #052e26; }
        .btn-detalle { background: rgba(255,255,255,0.1); color: #ffffff; padding: 8px 20px; border-radius: 999px; font-size: 14px; font-weight: 600; text-decoration: none; display: inline-block; border: 1px solid rgba(255,255,255,0.2); margin-right: 10px; transition: background 0.2s; }
        .btn-detalle:hover { background: rgba(255,255,255,0.2); text-decoration: none; color: #ffffff; }
    </style>
</head>
<body class="body">
    <jsp:include page="sidebar.jsp" />
    
    <div class="content" style="max-width: 1000px;">
        <div class="dir-greeting">📅 Comunidad</div>
        <h1 class="dir-titulo">Eventos y Encuentros</h1>
        <p style="color:#cbd5e1; margin-bottom:25px; font-size:15px;">Conéctate, aprende y crece junto a la comunidad de egresados</p>
        
        <%
            try (Connection conn = DatabaseConnection.getConnection();
                 Statement stmt = conn.createStatement();
                 ResultSet rs = stmt.executeQuery(
                    "SELECT * FROM evento ORDER BY fecha_hora DESC")) {
                
                boolean hayEventos = false;
                while (rs.next()) {
                    hayEventos = true;
                    int idEvento = rs.getInt("id_evento");
                    String titulo = rs.getString("titulo");
                    String descripcion = rs.getString("descripcion");
                    String fechaHora = rs.getString("fecha_hora");
                    String lugar = rs.getString("lugar");
                    String modalidad = rs.getString("modalidad") != null ? rs.getString("modalidad") : "Presencial";
                    int cupo = rs.getInt("cupo_maximo");
        %>
                    <div class="card ev-card">
                        <h3 class="ev-titulo"><%= titulo %></h3>
                        <p class="ev-desc">
                            <strong style="color:#94a3b8;">Descripción:</strong> 
                            <%= descripcion != null ? descripcion : "Sin descripción" %>
                        </p>
                        <div>
                            <span class="ev-badge">🕐 <%= fechaHora %></span>
                            <span class="ev-badge <%= modalidad.equalsIgnoreCase("Virtual") ? "virtual" : "presencial" %>">📍 <%= modalidad %></span>
                            <span class="ev-badge">🏛️ <%= lugar != null ? lugar : "Por definir" %></span>
                            <span class="ev-badge">👥 Cupo: <%= cupo > 0 ? cupo : "Ilimitado" %></span>
                        </div>
                        <br>
                        <a href="evento_detalle.jsp?id=<%= idEvento %>" class="btn-detalle">📖 Ver Detalle</a>
                        <% if (!esAdmin) { %>
                            <a href="asistencia?id_evento=<%= idEvento %>" class="btn-registrar">🎫 Registrar Asistencia</a>
                        <% } %>
                    </div>
        <%
                }
                if (!hayEventos) {
                    out.println("<div class='card ev-vacio'>No hay eventos programados en este momento. Vuelve pronto ✨</div>");
                }
            } catch (Exception e) {
                out.println("<div class='card ev-vacio' style='color:#fca5a5;'>❌ Error: " + e.getMessage() + "</div>");
            }
        %>
    </div>
</body>
</html>