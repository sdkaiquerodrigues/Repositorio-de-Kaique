package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Livro;
import util.Conexao;

public class LivroDAO {

    // 1. CADASTRAR LIVRO
    public void cadastrar(Livro livro) {
        String sql = "INSERT INTO livros (nome, autor, quantidade, faixa_etaria, categoria, ano_publicacao) VALUES (?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = Conexao.conectar(); 
             PreparedStatement pstm = conn.prepareStatement(sql)) {
             
            pstm.setString(1, livro.getNome());
            pstm.setString(2, livro.getAutor());
            pstm.setInt(3, livro.getQuantidade());
            pstm.setString(4, livro.getFaixaEtaria());
            pstm.setString(5, livro.getCategoria());
            pstm.setInt(6, livro.getAnoPublicacao());

            pstm.execute();
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao cadastrar livro: " + e.getMessage(), e);
        }
    }

    // 2. LISTAR TODOS OS LIVROS
    public List<Livro> listarTodos() {
        String sql = "SELECT * FROM livros ORDER BY id_livro";
        List<Livro> livros = new ArrayList<>();

        try (Connection conn = Conexao.conectar(); 
             PreparedStatement pstm = conn.prepareStatement(sql); 
             ResultSet rset = pstm.executeQuery()) {

            while (rset.next()) {
                Livro livro = new Livro();
                livro.setIdLivro(rset.getInt("id_livro"));
                livro.setNome(rset.getString("nome"));
                livro.setAutor(rset.getString("autor"));
                livro.setQuantidade(rset.getInt("quantidade"));
                livro.setFaixaEtaria(rset.getString("faixa_etaria"));
                livro.setCategoria(rset.getString("categoria"));
                livro.setAnoPublicacao(rset.getInt("ano_publicacao"));
                livros.add(livro);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao listar livros: " + e.getMessage(), e);
        }
        return livros;
    }

    // 3. BUSCAR LIVRO POR ID
    public Livro buscarPorId(int id) {
        String sql = "SELECT * FROM livros WHERE id_livro = ?";
        Livro livro = null;

        try (Connection conn = Conexao.conectar(); 
             PreparedStatement pstm = conn.prepareStatement(sql)) {
             
            pstm.setInt(1, id);
            
            try (ResultSet rset = pstm.executeQuery()) {
                if (rset.next()) {
                    livro = new Livro();
                    livro.setIdLivro(rset.getInt("id_livro"));
                    livro.setNome(rset.getString("nome"));
                    livro.setAutor(rset.getString("autor"));
                    livro.setQuantidade(rset.getInt("quantidade"));
                    livro.setFaixaEtaria(rset.getString("faixa_etaria"));
                    livro.setCategoria(rset.getString("categoria"));
                    livro.setAnoPublicacao(rset.getInt("ano_publicacao"));
                }
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao buscar livro por ID: " + e.getMessage(), e);
        }
        return livro;
    }

    // 4. EDITAR LIVRO
    public void editar(Livro livro) {
        String sql = "UPDATE livros SET nome = ?, autor = ?, quantidade = ?, faixa_etaria = ?, categoria = ?, ano_publicacao = ? WHERE id_livro = ?";

        try (Connection conn = Conexao.conectar(); 
             PreparedStatement pstm = conn.prepareStatement(sql)) {
             
            pstm.setString(1, livro.getNome());
            pstm.setString(2, livro.getAutor());
            pstm.setInt(3, livro.getQuantidade());
            pstm.setString(4, livro.getFaixaEtaria());
            pstm.setString(5, livro.getCategoria());
            pstm.setInt(6, livro.getAnoPublicacao());
            pstm.setInt(7, livro.getIdLivro());

            pstm.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao editar livro: " + e.getMessage(), e);
        }
    }

    // 5. EXCLUIR LIVRO
    public void excluir(int id) {
        String sql = "DELETE FROM livros WHERE id_livro = ?";

        try (Connection conn = Conexao.conectar(); 
             PreparedStatement pstm = conn.prepareStatement(sql)) {
             
            pstm.setInt(1, id);
            pstm.executeUpdate();
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao excluir livro: " + e.getMessage(), e);
        }
    }
}