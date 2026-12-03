/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package com.conectaegresados.dao;

import com.conectaegresados.model.Usuario;
import com.conectaegresados.util.PasswordHasher;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class UsuarioDAO {
    
    // =====================================================
    // VALIDAR INICIO DE SESIÓN
    // =====================================================
    public Usuario iniciarSesion(String correo, String contrasena) {
        String sql = "SELECT id_usuario, dni_ce, nombres, apellidos, correo, contrasena, "
                + "telefono, fecha_nacimiento, ciudad_pais, id_rol, activo "
                + "FROM usuario WHERE correo = ?";

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            pstmt.setString(1, correo);

            Usuario usuario;
            int idUsuario;
            boolean activo;
            String valorGuardado;
            try (ResultSet rs = pstmt.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }

                activo = rs.getBoolean("activo");
                idUsuario = rs.getInt("id_usuario");
                valorGuardado = rs.getString("contrasena");

                usuario = new Usuario();
                usuario.setIdUsuario(idUsuario);
                usuario.setDniCe(rs.getString("dni_ce"));
                usuario.setNombres(rs.getString("nombres"));
                usuario.setApellidos(rs.getString("apellidos"));
                usuario.setCorreo(rs.getString("correo"));
                usuario.setTelefono(rs.getString("telefono"));
                usuario.setFechaNacimiento(rs.getString("fecha_nacimiento"));
                usuario.setCiudadPais(rs.getString("ciudad_pais"));
                usuario.setIdRol(rs.getInt("id_rol"));
                usuario.setActivo(activo);
            }

            if (!activo) {
                return null;
            }

            boolean esHash = PasswordHasher.isEncodedHash(valorGuardado);
            boolean contrasenaValida = esHash
                    ? PasswordHasher.verify(contrasena, valorGuardado)
                    : PasswordHasher.verifyLegacyPlaintext(contrasena, valorGuardado);
            if (!contrasenaValida) {
                return null;
            }

            if (!esHash) {
                // Convert existing test accounts after their first successful login.
                actualizarHashLegacy(conn, idUsuario, contrasena);
            }
            return usuario;
        } catch (SQLException e) {
            System.out.println("❌ Error en la base de datos: " + e.getMessage());
        }

        return null;
    }

    private void actualizarHashLegacy(Connection conn, int idUsuario, String contrasena)
            throws SQLException {
        try (PreparedStatement pstmt = conn.prepareStatement(
                "UPDATE usuario SET contrasena = ? WHERE id_usuario = ?")) {
            pstmt.setString(1, PasswordHasher.hash(contrasena));
            pstmt.setInt(2, idUsuario);
            pstmt.executeUpdate();
        }
    }
}