<%-- 
    Document   : editar_perfil
    Created on : 25 set. 2026, 8:56:25 p. m.
    Author     : Usuario
--%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.conectaegresados.model.Usuario"%>
<%
    Usuario usuario = (Usuario) session.getAttribute("usuarioLogueado");
    if (usuario == null) { response.sendRedirect("login.jsp"); return; }
    String telefonoNacional = usuario.getTelefono();
    if (telefonoNacional != null && telefonoNacional.startsWith("+51")) {
        telefonoNacional = telefonoNacional.substring(3);
    }
    String[] carrerasDisponibles = {
        "Administración de Empresas", "Arquitectura", "Biología", "Ciencias de la Computación",
        "Ciencias de la Comunicación", "Contabilidad", "Derecho", "Diseño Gráfico", "Economía",
        "Educación", "Enfermería", "Ingeniería Ambiental", "Ingeniería Civil",
        "Ingeniería de Sistemas", "Ingeniería Industrial", "Ingeniería Mecánica",
        "Ingeniería Electrónica", "Ingeniería de Software", "Marketing", "Medicina Humana",
        "Negocios Internacionales", "Psicología", "Química", "Turismo y Hotelería"
    };
    String carreraActual = "";
    String situacionActual = "sin_actualizar";
    String errorCargaPerfil = null;
    try (java.sql.Connection conn = com.conectaegresados.dao.DatabaseConnection.getConnection();
         java.sql.PreparedStatement pstmt = conn.prepareStatement(
                 "SELECT carrera, situacion_actual FROM perfil_egresado WHERE id_usuario = ?")) {
        pstmt.setInt(1, usuario.getIdUsuario());
        try (java.sql.ResultSet rs = pstmt.executeQuery()) {
            if (rs.next()) {
                if (rs.getString("carrera") != null) {
                    carreraActual = rs.getString("carrera");
                }
                if (rs.getString("situacion_actual") != null) {
                    situacionActual = rs.getString("situacion_actual");
                }
            }
        }
    } catch (Exception e) {
        application.log("No se pudieron cargar los datos del perfil.", e);
        errorCargaPerfil = "No se pudieron cargar los datos guardados del perfil.";
    }
    boolean carreraCatalogada = false;
    for (String carrera : carrerasDisponibles) {
        if (carrera.equals(carreraActual)) {
            carreraCatalogada = true;
            break;
        }
    }
    String carreraPersonalizada = carreraCatalogada ? "" : carreraActual;
%>
<%!
    private String escaparAtributoHtml(String valor) {
        if (valor == null) return "";
        return valor.replace("&", "&amp;").replace("\"", "&quot;")
                .replace("<", "&lt;").replace(">", "&gt;").replace("'", "&#39;");
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Editar Perfil - ConectaEgresados</title>
    <%@ include file="includes/bootstrap-head.jspf" %>
    
    <!-- Estilos locales MÍNIMOS para pestañas -->
    <style>
        .tabs { display: flex; border-bottom: 2px solid rgba(255,255,255,0.1); margin-bottom: 25px; flex-wrap: wrap; }
        .tab-btn { padding: 12px 20px; background: none; border: none; cursor: pointer; font-size: 14px; font-weight: 600; color: #94a3b8; border-bottom: 3px solid transparent; margin-bottom: -2px; transition: all 0.2s; }
        .tab-btn:hover { color: #34d399; }
        .tab-btn.active { color: #34d399; border-bottom-color: #10b981; }
        .tab-content { display: none; }
        .tab-content.active { display: block; animation: fadeIn 0.3s; }
        @keyframes fadeIn { from { opacity: 0; transform: translateY(10px); } to { opacity: 1; transform: translateY(0); } }
        .item-list { margin-top: 15px; }
        .item { background: rgba(255,255,255,0.05); padding: 12px 15px; border-radius: 8px; margin-bottom: 10px; border-left: 3px solid #10b981; color: #ffffff; }
        .item small { color: #94a3b8; }
        .edit-seccion-titulo { color: #34d399 !important; font-size: 18px; font-weight: 700; margin-bottom: 15px; }
        .edit-lista-titulo { color: #ffffff; margin-top: 20px; margin-bottom: 12px; font-size: 15px; font-weight: 600; }
        .edit-vacio { color: #94a3b8; font-size: 14px; }
        .edit-habilidad { background: rgba(16,185,129,0.15); color: #6ee7b7; padding: 5px 12px; border-radius: 999px; font-size: 12px; margin-right: 6px; display: inline-block; margin-bottom: 6px; }
        .edit-volver { color: #94a3b8; text-decoration: none; display: inline-block; margin-top: 20px; font-size: 14px; }
        .edit-volver:hover { color: #34d399; text-decoration: none; }
        .edit-btn-guardar { background: #10b981; color: #052e26; padding: 10px 24px; border-radius: 999px; font-size: 14px; font-weight: 600; border: none; cursor: pointer; transition: background 0.2s, transform 0.2s; }
        .edit-btn-guardar:hover { background: #d1fae5; transform: translateY(-1px); }
        .edit-btn-agregar { background: rgba(255,255,255,0.08); color: #ffffff; border: 1px solid rgba(255,255,255,0.25); padding: 8px 20px; border-radius: 999px; font-size: 13px; font-weight: 600; cursor: pointer; transition: background 0.2s; }
        .edit-btn-agregar:hover { background: rgba(255,255,255,0.16); }
        .phone-input { display: flex; align-items: stretch; }
        .phone-country-code { display: flex; align-items: center; padding: 0 14px; border: 1px solid rgba(255,255,255,0.15); border-right: 0; border-radius: 6px 0 0 6px; background: rgba(255,255,255,0.08); color: #cbd5e1; }
        .phone-input input { min-width: 0; flex: 1; width: auto; border-radius: 0 6px 6px 0; }
        #carrera option, #situacion_actual option { color: #1f2937; background-color: #ffffff; }
    </style>
</head>
<body class="body">
<jsp:include page="sidebar.jsp" />
<div class="content" style="max-width: 950px;">
    
    <!-- Título estilo welcome -->
    <div class="dir-greeting">✏️ Cuenta</div>
    <h1 class="dir-titulo">Editar Mi Perfil</h1>
    <p style="color:#cbd5e1; margin-bottom:25px; font-size:15px;">Actualiza tu información personal, académica y profesional</p>
    
    <% 
        String mensaje = (String) session.getAttribute("mensaje");
        if (mensaje != null) {
            session.removeAttribute("mensaje");
    %>
        <div class="alert <%= mensaje.startsWith("❌") ? "error" : "success" %>"><%= mensaje %></div>
    <% } %>
    
    <!-- PESTAÑAS -->
    <div class="tabs">
        <button class="tab-btn active" onclick="openTab(event, 'datos')">👤 Datos Personales</button>
        <button class="tab-btn" onclick="openTab(event, 'academica')">📜 Académica</button>
        <button class="tab-btn" onclick="openTab(event, 'laboral')">💼 Laboral</button>
        <button class="tab-btn" onclick="openTab(event, 'habilidades')">⚡ Habilidades</button>
    </div>
    
    <!-- PESTAÑA 1: DATOS PERSONALES -->
    <div id="datos" class="tab-content active">
        <div class="card">
            <h3 class="edit-seccion-titulo">👤 Información Básica</h3>
            <form action="editar_perfil" method="POST">
                <div class="form-group">
                    <label for="telefono" style="color:#cbd5e1;">📱 Teléfono (Perú):</label>
                    <div class="phone-input">
                        <span class="phone-country-code" aria-label="Código de país Perú">+51</span>
                        <input type="tel" id="telefono" name="telefono" value="<%= telefonoNacional != null ? telefonoNacional : "" %>"
                               minlength="9" maxlength="9" inputmode="numeric" pattern="[0-9]{9}"
                               data-digits-only placeholder="912345678" autocomplete="tel-national"
                               style="background:rgba(255,255,255,0.08); border-color:rgba(255,255,255,0.15); color:#fff;">
                    </div>
                </div>
                <div class="form-group">
                    <label style="color:#cbd5e1;">📍 Ciudad / País:</label>
                    <input type="text" name="ciudad_pais" value="<%= usuario.getCiudadPais() != null ? usuario.getCiudadPais() : "" %>" style="background:rgba(255,255,255,0.08); border-color:rgba(255,255,255,0.15); color:#fff;">
                </div>
                <div class="form-group">
                    <label style="color:#cbd5e1;">🎓 Carrera:</label>
                    <select id="carrera" name="carrera" style="background:rgba(255,255,255,0.08); border-color:rgba(255,255,255,0.15); color:#fff;">
                        <option value="">Selecciona tu carrera</option>
                        <% for (String carrera : carrerasDisponibles) { %>
                            <option value="<%= carrera %>" <%= carrera.equals(carreraActual) ? "selected" : "" %>><%= carrera %></option>
                        <% } %>
                        <option value="Otra" <%= carreraCatalogada || carreraActual.isEmpty() ? "" : "selected" %>>Otra (especificar)</option>
                    </select>
                    <input type="text" id="carrera_personalizada" name="carrera_personalizada"
                           value="<%= escaparAtributoHtml(carreraPersonalizada) %>"
                           placeholder="Escribe tu carrera" <%= carreraCatalogada || carreraActual.isEmpty() ? "hidden" : "required" %>
                           style="margin-top:10px; background:rgba(255,255,255,0.08); border-color:rgba(255,255,255,0.15); color:#fff;">
                    <% if (errorCargaPerfil != null) { %>
                        <small style="color:#fca5a5;"><%= errorCargaPerfil %></small>
                    <% } %>
                </div>
                <div class="form-group">
                    <label for="situacion_actual" style="color:#cbd5e1;">📌 Situación actual:</label>
                    <select id="situacion_actual" name="situacion_actual" required
                            style="background:rgba(255,255,255,0.08); border-color:rgba(255,255,255,0.15); color:#fff;">
                        <option value="sin_actualizar" <%= "sin_actualizar".equals(situacionActual) ? "selected" : "" %>>Aún no actualizo mi situación</option>
                        <option value="trabaja" <%= "trabaja".equals(situacionActual) ? "selected" : "" %>>Trabajo actualmente</option>
                        <option value="estudia" <%= "estudia".equals(situacionActual) ? "selected" : "" %>>Estudio o llevo cursos de capacitación</option>
                        <option value="practicas" <%= "practicas".equals(situacionActual) ? "selected" : "" %>>Realizo prácticas o pasantía</option>
                        <option value="sin_trabajo" <%= "sin_trabajo".equals(situacionActual) ? "selected" : "" %>>No trabajo ni realizo prácticas/pasantías</option>
                    </select>
                    <small style="color:#94a3b8;">Elige una situación principal y actualízala cuando cambie.</small>
                </div>
                <div class="form-group">
                    <label style="color:#cbd5e1;">📅 Año de egreso:</label>
                    <input type="number" name="anio_egreso" min="1950" max="2030" placeholder="Ej: 2022" style="background:rgba(255,255,255,0.08); border-color:rgba(255,255,255,0.15); color:#fff;">
                </div>
                <div class="form-group">
                    <label style="color:#cbd5e1;">🔗 LinkedIn (URL):</label>
                    <input type="url" name="linkedin" placeholder="https://linkedin.com/in/tu-perfil" style="background:rgba(255,255,255,0.08); border-color:rgba(255,255,255,0.15); color:#fff;">
                </div>
                <div class="form-group">
                    <label style="color:#cbd5e1;">📝 Biografía:</label>
                    <textarea name="biografia" rows="4" placeholder="Cuéntanos sobre ti..." style="background:rgba(255,255,255,0.08); border-color:rgba(255,255,255,0.15); color:#fff;"></textarea>
                </div>
                <button type="submit" class="edit-btn-guardar">💾 Guardar Cambios</button>
            </form>
        </div>
    </div>
    
    <!-- PESTAÑA 2: INFORMACIÓN ACADÉMICA -->
    <div id="academica" class="tab-content">
        <div class="card">
            <h3 class="edit-seccion-titulo">📜 Agregar Título / Grado</h3>
            <form action="perfil_detalle" method="POST">
                <input type="hidden" name="tipo" value="academica">
                <div class="form-group">
                    <label style="color:#cbd5e1;">Grado / Título obtenido:</label>
                    <input type="text" name="grado" required placeholder="Ej: Bachiller en Ingeniería de Sistemas" style="background:rgba(255,255,255,0.08); border-color:rgba(255,255,255,0.15); color:#fff;">
                </div>
                <div class="form-group">
                    <label style="color:#cbd5e1;">Institución:</label>
                    <input type="text" name="institucion" required placeholder="Ej: Universidad de la Vida" style="background:rgba(255,255,255,0.08); border-color:rgba(255,255,255,0.15); color:#fff;">
                </div>
                <div class="form-group">
                    <label style="color:#cbd5e1;">Año de graduación:</label>
                    <input type="number" name="anio_graduacion" min="1950" max="2030" required style="background:rgba(255,255,255,0.08); border-color:rgba(255,255,255,0.15); color:#fff;">
                </div>
                <button type="submit" class="edit-btn-agregar">➕ Agregar</button>
            </form>
            
            <div class="item-list">
                <h4 class="edit-lista-titulo">📋 Registrados:</h4>
                <% 
                    try (java.sql.Connection conn = com.conectaegresados.dao.DatabaseConnection.getConnection();
                         java.sql.PreparedStatement pstmt = conn.prepareStatement(
                            "SELECT grado_obtenido, institucion, anio_graduacion FROM informacion_academica WHERE id_usuario = ? ORDER BY anio_graduacion DESC")) {
                        pstmt.setInt(1, usuario.getIdUsuario());
                        java.sql.ResultSet rs = pstmt.executeQuery();
                        boolean hay = false;
                        while (rs.next()) {
                            hay = true;
                %>
                <div class="item">
                    <strong><%= rs.getString("grado_obtenido") %></strong><br>
                    <small><%= rs.getString("institucion") %> · <%= rs.getInt("anio_graduacion") %></small>
                </div>
                <%
                        }
                        if (!hay) out.println("<p class='edit-vacio'>No hay registros aún.</p>");
                    } catch (Exception e) { out.println("<p style='color:#fca5a5;'>Error: " + e.getMessage() + "</p>"); }
                %>
            </div>
        </div>
    </div>
    
    <!-- PESTAÑA 3: EXPERIENCIA LABORAL -->
    <div id="laboral" class="tab-content">
        <div class="card">
            <h3 class="edit-seccion-titulo">💼 Agregar Experiencia Laboral</h3>
            <form action="perfil_detalle" method="POST">
                <input type="hidden" name="tipo" value="laboral">
                <div class="form-group">
                    <label style="color:#cbd5e1;">Empresa:</label>
                    <input type="text" name="empresa" required style="background:rgba(255,255,255,0.08); border-color:rgba(255,255,255,0.15); color:#fff;">
                </div>
                <div class="form-group">
                    <label style="color:#cbd5e1;">Cargo:</label>
                    <input type="text" name="cargo" required style="background:rgba(255,255,255,0.08); border-color:rgba(255,255,255,0.15); color:#fff;">
                </div>
                <div style="display:grid; grid-template-columns:1fr 1fr; gap:15px;">
                    <div class="form-group">
                        <label style="color:#cbd5e1;">Fecha inicio:</label>
                        <input type="date" name="fecha_inicio" style="background:rgba(255,255,255,0.08); border-color:rgba(255,255,255,0.15); color:#fff;">
                    </div>
                    <div class="form-group">
                        <label style="color:#cbd5e1;">Fecha fin:</label>
                        <input type="date" name="fecha_fin" style="background:rgba(255,255,255,0.08); border-color:rgba(255,255,255,0.15); color:#fff;">
                    </div>
                </div>
                <div class="form-group">
                    <label style="color:#cbd5e1;">Sector:</label>
                    <input type="text" name="sector" placeholder="Ej: Tecnología, Educación..." style="background:rgba(255,255,255,0.08); border-color:rgba(255,255,255,0.15); color:#fff;">
                </div>
                <div class="form-group" style="display:flex; align-items:center; gap:10px;">
                    <input type="checkbox" name="es_actual" value="1" style="width:auto;">
                    <label style="margin:0; color:#cbd5e1; text-transform:none; letter-spacing:0;">Es mi trabajo actual</label>
                </div>
                <button type="submit" class="edit-btn-agregar">➕ Agregar</button>
            </form>
            
            <div class="item-list">
                <h4 class="edit-lista-titulo">📋 Registrados:</h4>
                <% 
                    try (java.sql.Connection conn = com.conectaegresados.dao.DatabaseConnection.getConnection();
                         java.sql.PreparedStatement pstmt = conn.prepareStatement(
                            "SELECT empresa, cargo, fecha_inicio, fecha_fin, es_actual, sector FROM experiencia_laboral WHERE id_usuario = ? ORDER BY fecha_inicio DESC")) {
                        pstmt.setInt(1, usuario.getIdUsuario());
                        java.sql.ResultSet rs = pstmt.executeQuery();
                        boolean hay = false;
                        while (rs.next()) {
                            hay = true;
                %>
                <div class="item">
                    <strong><%= rs.getString("cargo") %></strong> en <%= rs.getString("empresa") %>
                    <% if (rs.getBoolean("es_actual")) { %><span class="badge activo">Actual</span><% } %><br>
                    <small><%= rs.getString("fecha_inicio") %> - <%= rs.getString("fecha_fin") != null ? rs.getString("fecha_fin") : "Presente" %> · <%= rs.getString("sector") != null ? rs.getString("sector") : "—" %></small>
                </div>
                <%
                        }
                        if (!hay) out.println("<p class='edit-vacio'>No hay registros aún.</p>");
                    } catch (Exception e) { out.println("<p style='color:#fca5a5;'>Error: " + e.getMessage() + "</p>"); }
                %>
            </div>
        </div>
    </div>
    
    <!-- PESTAÑA 4: HABILIDADES -->
    <div id="habilidades" class="tab-content">
        <div class="card">
            <h3 class="edit-seccion-titulo">⚡ Agregar Habilidad</h3>
            <form action="perfil_detalle" method="POST">
                <input type="hidden" name="tipo" value="habilidad">
                <div style="display:grid; grid-template-columns:2fr 1fr 1fr; gap:15px;">
                    <div class="form-group">
                        <label style="color:#cbd5e1;">Habilidad:</label>
                        <input type="text" name="habilidad" required placeholder="Ej: Java, Python, Liderazgo..." style="background:rgba(255,255,255,0.08); border-color:rgba(255,255,255,0.15); color:#fff;">
                    </div>
                    <div class="form-group">
                        <label style="color:#cbd5e1;">Tipo:</label>
                        <select name="tipo_habilidad" style="background:rgba(255,255,255,0.08); border-color:rgba(255,255,255,0.15); color:#fff;">
                            <option value="Técnica" style="color:#000;">Técnica</option>
                            <option value="Blanda" style="color:#000;">Blanda</option>
                            <option value="Idioma" style="color:#000;">Idioma</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label style="color:#cbd5e1;">Nivel (1-100):</label>
                        <input type="number" name="nivel" min="1" max="100" value="70" style="background:rgba(255,255,255,0.08); border-color:rgba(255,255,255,0.15); color:#fff;">
                    </div>
                </div>
                <button type="submit" class="edit-btn-agregar">➕ Agregar</button>
            </form>
            
            <div class="item-list">
                <h4 class="edit-lista-titulo">📋 Registradas:</h4>
                <% 
                    try (java.sql.Connection conn = com.conectaegresados.dao.DatabaseConnection.getConnection();
                         java.sql.PreparedStatement pstmt = conn.prepareStatement(
                            "SELECT ch.nombre_habilidad, ch.tipo, he.nivel_dominio " +
                            "FROM habilidad_egresado he JOIN catalogo_habilidad ch ON he.id_habilidad = ch.id_habilidad " +
                            "WHERE he.id_usuario = ?")) {
                        pstmt.setInt(1, usuario.getIdUsuario());
                        java.sql.ResultSet rs = pstmt.executeQuery();
                        boolean hay = false;
                        while (rs.next()) {
                            hay = true;
                %>
                <span class="edit-habilidad"><%= rs.getString("nombre_habilidad") %> · <%= rs.getString("tipo") %> · <%= rs.getInt("nivel_dominio") %>%</span>
                <%
                        }
                        if (!hay) out.println("<p class='edit-vacio'>No hay habilidades registradas aún.</p>");
                    } catch (Exception e) { out.println("<p style='color:#fca5a5;'>Error: " + e.getMessage() + "</p>"); }
                %>
            </div>
        </div>
    </div>
    
    <a href="perfil.jsp" class="edit-volver">← Volver a ver mi perfil</a>
</div>

<script>
document.querySelectorAll("[data-digits-only]").forEach(function (input) {
    input.addEventListener("input", function () {
        input.value = input.value.replace(/[^0-9]/g, "");
    });
});

function openTab(evt, tabName) {
    var i, tabcontent, tablinks;
    tabcontent = document.getElementsByClassName("tab-content");
    for (i = 0; i < tabcontent.length; i++) {
        tabcontent[i].className = tabcontent[i].className.replace(" active", "");
    }
    tablinks = document.getElementsByClassName("tab-btn");
    for (i = 0; i < tablinks.length; i++) {
        tablinks[i].className = tablinks[i].className.replace(" active", "");
    }
    document.getElementById(tabName).className += " active";
    evt.currentTarget.className += " active";
}

const carreraSelect = document.getElementById("carrera");
const carreraPersonalizadaInput = document.getElementById("carrera_personalizada");

function actualizarCampoCarrera() {
    const esOtraCarrera = carreraSelect.value === "Otra";
    carreraPersonalizadaInput.hidden = !esOtraCarrera;
    carreraPersonalizadaInput.required = esOtraCarrera;
    if (!esOtraCarrera) {
        carreraPersonalizadaInput.value = "";
    }
}

carreraSelect.addEventListener("change", actualizarCampoCarrera);
actualizarCampoCarrera();
</script>
</body>
</html>