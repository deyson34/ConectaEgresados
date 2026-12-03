<%-- 
    Document   : registro
    Created on : 25 set. 2026, 8:31:32 p. m.
    Author     : Usuario
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>ConectaEgresados - Registro</title>
    <%@ include file="includes/bootstrap-head.jspf" %>
    <style>
        .phone-input { display: flex; align-items: stretch; }
        .phone-country-code {
            display: flex;
            align-items: center;
            padding: 0 14px;
            border: 1px solid #cbd5e1;
            border-right: 0;
            border-radius: 6px 0 0 6px;
            background: #fff;
            color: #334155;
            font-size: 14px;
        }
        .phone-input input { min-width: 0; flex: 1; width: auto; border-radius: 0 6px 6px 0; }
    </style>
</head>
<body class="login-body">
    <div class="login-container register-container">

        <div class="login-logo">
            <svg width="56" height="56" viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">
                <circle cx="32" cy="32" r="30" fill="#064e3b"/>
                <circle cx="32" cy="32" r="30" fill="none" stroke="#10b981" stroke-width="2"/>
                <path d="M32 16 L52 24 L32 32 L12 24 Z" fill="#10b981"/>
                <path d="M20 27.5 V37 C20 40 25.5 43 32 43 C38.5 43 44 40 44 37 V27.5" 
                      fill="none" stroke="#d1fae5" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/>
                <line x1="52" y1="24" x2="52" y2="35" stroke="#d1fae5" stroke-width="2.2" stroke-linecap="round"/>
            </svg>
        </div>

        <h1>Registro de Egresado</h1>
        <p class="subtitle">Crea tu cuenta para acceder al sistema</p>

        <% if (request.getAttribute("error") != null) { %>
            <div class="alert error"><%= request.getAttribute("error") %></div>
        <% } %>
        <% if (request.getAttribute("exito") != null) { %>
            <div class="alert success"><%= request.getAttribute("exito") %></div>
        <% } %>

        <form action="registro" method="POST">

            <div class="form-group">
                <label for="dni_ce">DNI (8 dígitos)</label>
                <input type="text" id="dni_ce" name="dni_ce" required minlength="8" maxlength="8"
                       inputmode="numeric" pattern="[0-9]{8}" title="Ingresa exactamente 8 dígitos."
                       data-digits-only placeholder="Ej: 71234567" autocomplete="off">
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label for="nombres">Nombres</label>
                    <input type="text" id="nombres" name="nombres" required minlength="2" maxlength="80"
                           data-letters-only title="Usa letras, espacios, guiones o apóstrofes."
                           autocomplete="given-name" placeholder="Ej: María">
                </div>
                <div class="form-group">
                    <label for="apellidos">Apellidos</label>
                    <input type="text" id="apellidos" name="apellidos" required minlength="2" maxlength="80"
                           data-letters-only title="Usa letras, espacios, guiones o apóstrofes."
                           autocomplete="family-name" placeholder="Ej: González Pérez">
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label for="correo">Correo electrónico</label>
                    <input type="email" id="correo" name="correo" required maxlength="254"
                           title="Ingresa un correo válido, por ejemplo nombre@gmail.com o nombre@unidelavida.edu.pe."
                           placeholder="tucorreo@ejemplo.com" autocomplete="email">
                </div>
                <div class="form-group">
                    <label for="telefono">Teléfono (Perú)</label>
                    <div class="phone-input">
                        <span class="phone-country-code" aria-label="Código de país Perú">+51</span>
                        <input type="tel" id="telefono" name="telefono" minlength="9" maxlength="9"
                               inputmode="numeric" pattern="[0-9]{9}" title="Ingresa los 9 dígitos del número peruano."
                               data-digits-only placeholder="912345678" autocomplete="tel-national">
                    </div>
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label for="fecha_nacimiento">Fecha de nacimiento</label>
                    <input type="date" id="fecha_nacimiento" name="fecha_nacimiento">
                </div>
                <div class="form-group">
                    <label for="ciudad_pais">Ciudad / País</label>
                    <input type="text" id="ciudad_pais" name="ciudad_pais" maxlength="100"
                           data-place-only title="Usa letras y separadores habituales, por ejemplo: Arequipa, Perú."
                           placeholder="Ej: Arequipa, Perú">
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label for="contrasena">Contraseña</label>
                    <input type="password" id="contrasena" name="contrasena" required minlength="10" maxlength="128"
                           placeholder="Mínimo 10 caracteres" autocomplete="new-password">
                </div>
                <div class="form-group">
                    <label for="confirmar_contrasena">Confirmar contraseña</label>
                    <input type="password" id="confirmar_contrasena" name="confirmar_contrasena"
                           required minlength="10" maxlength="128" autocomplete="new-password">
                </div>
            </div>

            <button type="submit" class="btn btn-primary login-btn">Registrarme</button>
        </form>

        <p class="footer-text">¿Ya tienes cuenta? <a href="login.jsp">Inicia sesión aquí</a></p>
    </div>
    <script>
        document.querySelectorAll("[data-digits-only]").forEach(function (input) {
            input.addEventListener("input", function () {
                input.value = input.value.replace(/[^0-9]/g, "");
            });
        });

        document.querySelectorAll("[data-letters-only]").forEach(function (input) {
            input.addEventListener("input", function () {
                input.value = input.value.replace(/[^\p{L}\p{M} '\u2019-]/gu, "");
            });
        });

        var ciudadPais = document.querySelector("[data-place-only]");
        ciudadPais.addEventListener("input", function () {
            ciudadPais.value = ciudadPais.value.replace(/[^\p{L}\p{M}\s,.'\u2019()\/-]/gu, "");
        });

        var fechaNacimiento = document.getElementById("fecha_nacimiento");
        var hoy = new Date();
        hoy.setMinutes(hoy.getMinutes() - hoy.getTimezoneOffset());
        fechaNacimiento.max = hoy.toISOString().slice(0, 10);
    </script>
</body>
</html>