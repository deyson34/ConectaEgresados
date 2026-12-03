<%-- 
    Document   : mis_eventos
    Created on : 25 set. 2026, 10:27:58 p. m.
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
    <title>Mis Eventos - ConectaEgresados</title>
    <%@ include file="includes/bootstrap-head.jspf" %>
    
    <style>
        .evento-card { border-left: 4px solid #2dd4bf; }
        .evento-titulo { color: #ffffff; font-size: 18px; font-weight: 700; margin-bottom: 8px; }
        .evento-detalle { color: #94a3b8; font-size: 14px; margin-bottom: 12px; }
        .evento-vacio { text-align: center; color: #94a3b8; padding: 40px 20px; font-size: 15px; }
        .evento-vacio a { color: #5eead4; font-weight: 600; text-decoration: none; }
        .evento-vacio a:hover { text-decoration: underline; }
    </style>
</head>
<body class="body">
    <jsp:include page="sidebar.jsp" />
    
    <div class="content" style="max-width: 900px;">
        <div class="dir-greeting">🎫 Actividad</div>
        <h1 class="dir-titulo">Eventos a los que Asisto</h1>
        <p style="color:#cbd5e1; margin-bottom:25px; font-size:15px;">Confirma tu asistencia y mantente informado</p>
        
        <%
            try (Connection conn = DatabaseConnection.getConnection();
                 PreparedStatement pstmt = conn.prepareStatement(
                    "SELECT e.titulo, e.fecha_hora, e.lugar, e.modalidad, a.confirmado, a.fecha_registro " +
                    "FROM asistencia a JOIN evento e ON a.id_evento = e.id_evento " +
                    "WHERE a.id_usuario = ? ORDER BY e.fecha_hora DESC")) {
                pstmt.setInt(1, idUsuario);
                ResultSet rs = pstmt.executeQuery();
                boolean hayEventos = false;
                while (rs.next()) {
                    hayEventos = true;
                    String titulo = rs.getString("titulo");
                    String fechaHora = rs.getString("fecha_hora");
                    String lugar = rs.getString("lugar");
                    String modalidad = rs.getString("modalidad");
                    boolean confirmado = rs.getBoolean("confirmado");
        %>
                    <div class="card evento-card">
                        <h3 class="evento-titulo"><%= titulo %></h3>
                        <p class="evento-detalle">📅 <%= fechaHora %> · 📍 <%= modalidad %> · 🏛️ <%= lugar != null ? lugar : "Por definir" %></p>
                        <p>
                            <strong style="color:#cbd5e1;">Estado:</strong> 
                            <% if (confirmado) { %>
                                <span style="color:#6ee7b7; font-weight:600;">✅ Asistencia confirmada</span>
                            <% } else { %>
                                <span style="color:#fbbf24; font-weight:600;">⏳ Pendiente de confirmación</span>
                            <% } %>
                        </p>
                    </div>
        <%
                }
                if (!hayEventos) {
                    out.println("<div class='card evento-vacio'>Aún no estás registrado en ningún evento. <a href='eventos.jsp'>Ver eventos disponibles →</a></div>");
                }
            } catch (Exception e) {
                out.println("<div class='card evento-vacio' style='color:#fca5a5;'>❌ Error: " + e.getMessage() + "</div>");
            }
        %>
    </div>
</body>
</html>