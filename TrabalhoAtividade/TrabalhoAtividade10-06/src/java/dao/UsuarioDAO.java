package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Usuario;
import util.Conexao;

public class UsuarioDAO {

    // 1. CADASTRAR USUÁRIO
    public void cadastrar(Usuario usuario) {
        String sql = "INSERT INTO usuarios (nome, data_nascimento, email, senha, status) VALUES (?, ?, ?, ?, ?)";
        
        // Try-with-resources: fecha a conexão e o statement automaticamente
        try (Connection conn = Conexao.conectar(); 
             PreparedStatement pstm = conn.prepareStatement(sql)) {
             
            pstm.setString(1, usuario.getNome());
            pstm.setDate(2, usuario.getDataNascimento());
            pstm.setString(3, usuario.getEmail());
            pstm.setString(4, usuario.getSenha());
            pstm.setString(5, usuario.getStatus());

            pstm.execute();
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao cadastrar usuário: " + e.getMessage(), e);
        }
    }

    // 2. LISTAR TODOS OS USUÁRIOS
    public List<Usuario> listarTodos() {
        String sql = "SELECT * FROM usuarios ORDER BY id_usuario";
        List<Usuario> usuarios = new ArrayList<>();

        try (Connection conn = Conexao.conectar(); 
             PreparedStatement pstm = conn.prepareStatement(sql); 
             ResultSet rset = pstm.executeQuery()) {

            while (rset.next()) {
                Usuario usuario = new Usuario();
                usuario.setIdUsuario(rset.getInt("id_usuario"));
                usuario.setNome(rset.getString("nome"));
                usuario.setDataNascimento(rset.getDate("data_nascimento"));
                usuario.setEmail(rset.getString("email"));
                usuario.setSenha(rset.getString("senha"));
                usuario.setStatus(rset.getString("status"));
                usuarios.add(usuario);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao listar usuários: " + e.getMessage(), e);
        }
        return usuarios;
    }

    // 3. BUSCAR USUÁRIO POR ID (Para edição)
    public Usuario buscarPorId(int id) {
        String sql = "SELECT * FROM usuarios WHERE id_usuario = ?";
        Usuario usuario = null;

        try (Connection conn = Conexao.conectar(); 
             PreparedStatement pstm = conn.prepareStatement(sql)) {
             
            pstm.setInt(1, id);
            
            try (ResultSet rset = pstm.executeQuery()) {
                if (rset.next()) {
                    usuario = new Usuario();
                    usuario.setIdUsuario(rset.getInt("id_usuario"));
                    usuario.setNome(rset.getString("nome"));
                    usuario.setDataNascimento(rset.getDate("data_nascimento"));
                    usuario.setEmail(rset.getString("email"));
                    usuario.setSenha(rset.getString("senha"));
                    usuario.setStatus(rset.getString("status"));
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao buscar usuário por ID: " + e.getMessage(), e);
        }
        return usuario;
    }

    // 4. EDITAR USUÁRIO
    public void editar(Usuario usuario) {
        String sql = "UPDATE usuarios SET nome = ?, data_nascimento = ?, email = ?, senha = ?, status = ? WHERE id_usuario = ?";

        try (Connection conn = Conexao.conectar(); 
             PreparedStatement pstm = conn.prepareStatement(sql)) {
             
            pstm.setString(1, usuario.getNome());
            pstm.setDate(2, usuario.getDataNascimento());
            pstm.setString(3, usuario.getEmail());
            pstm.setString(4, usuario.getSenha());
            pstm.setString(5, usuario.getStatus());
            pstm.setInt(6, usuario.getIdUsuario());

            pstm.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao editar usuário: " + e.getMessage(), e);
        }
    }

    // 5. EXCLUIR USUÁRIO
    public void excluir(int id) {
        String sql = "DELETE FROM usuarios WHERE id_usuario = ?";

        try (Connection conn = Conexao.conectar(); 
             PreparedStatement pstm = conn.prepareStatement(sql)) {
             
            pstm.setInt(1, id);
            pstm.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao excluir usuário: " + e.getMessage(), e);
        }
    }

    // 6. AUTENTICAR LOGIN (Regra de Negócio)
    public Usuario autenticar(String email, String senha) {
        String sql = "SELECT * FROM usuarios WHERE email = ? AND senha = ? AND status = 'Ativo'";
        Usuario usuario = null;

        try (Connection conn = Conexao.conectar(); 
             PreparedStatement pstm = conn.prepareStatement(sql)) {
             
            pstm.setString(1, email);
            pstm.setString(2, senha);
            
            try (ResultSet rset = pstm.executeQuery()) {
                if (rset.next()) {
                    usuario = new Usuario();
                    usuario.setIdUsuario(rset.getInt("id_usuario"));
                    usuario.setNome(rset.getString("nome"));
                    usuario.setEmail(rset.getString("email"));
                    usuario.setDataNascimento(rset.getDate("data_nascimento"));
                    usuario.setStatus(rset.getString("status"));
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erro na autenticação: " + e.getMessage(), e);
        }
        return usuario;
    }
}