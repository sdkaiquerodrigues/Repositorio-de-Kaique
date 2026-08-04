package dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import model.Emprestimo;
import util.Conexao;

public class EmprestimoDAO {

    // 1. REALIZAR EMPRÉSTIMO (Com nomes de colunas corrigidos de acordo com o pgAdmin)
    public void registrarEmprestimo(Emprestimo emp) {
        String sqlEmprestimo = "INSERT INTO emprestimos (id_usuario, id_livro, data_emprestimo, data_prevista_devolucao, status, multa) VALUES (?, ?, ?, ?, 'Ativo', 0)";
        String sqlSubtraiEstoque = "UPDATE livros SET quantidade = quantidade - 1 WHERE id_livro = ?";

        try (Connection conn = Conexao.conectar()) {
            conn.setAutoCommit(false); // Transação segura

            try (PreparedStatement pstm1 = conn.prepareStatement(sqlEmprestimo);
                 PreparedStatement pstm2 = conn.prepareStatement(sqlSubtraiEstoque)) {
                
                pstm1.setInt(1, emp.getIdUsuario());
                pstm1.setInt(2, emp.getIdLivro());
                pstm1.setDate(3, emp.getDataEmprestimo());
                pstm1.setDate(4, emp.getDataDevolucaoPrevista());
                pstm1.execute();

                pstm2.setInt(1, emp.getIdLivro());
                pstm2.executeUpdate();

                conn.commit(); // Executa as duas operações com segurança
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao registrar empréstimo: " + e.getMessage(), e);
        }
    }

    // 2. LISTAR EMPRÉSTIMOS (Buscando os nomes exatos do banco)
    public List<Emprestimo> listarTodos() {
        String sql = "SELECT e.*, u.nome AS nome_usuario, l.nome AS nome_livro FROM emprestimos e "
                   + "JOIN usuarios u ON e.id_usuario = u.id_usuario "
                   + "JOIN livros l ON e.id_livro = l.id_livro ORDER BY e.id_emprestimo DESC";
        List<Emprestimo> lista = new ArrayList<>();

        try (Connection conn = Conexao.conectar();
             PreparedStatement pstm = conn.prepareStatement(sql);
             ResultSet rset = pstm.executeQuery()) {

            while (rset.next()) {
                Emprestimo emp = new Emprestimo();
                emp.setIdEmprestimo(rset.getInt("id_emprestimo"));
                emp.setIdUsuario(rset.getInt("id_usuario"));
                emp.setIdLivro(rset.getInt("id_livro"));
                emp.setDataEmprestimo(rset.getDate("data_emprestimo"));
                emp.setDataDevolucaoPrevista(rset.getDate("data_prevista_devolucao")); // Corrigido
                emp.setDataDevolucaoReal(rset.getDate("data_real_devolucao"));         // Corrigido
                emp.setMulta(rset.getDouble("multa"));
                emp.setStatus(rset.getString("status"));
                emp.setNomeUsuario(rset.getString("nome_usuario"));
                emp.setNomeLivro(rset.getString("nome_livro"));
                lista.add(emp);
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao listar empréstimos: " + e.getMessage(), e);
        }
        return lista;
    }

    // 3. REGISTRAR DEVOLUÇÃO (Atualizando as colunas exatas do banco)
    public void registrarDevolucao(int idEmprestimo, java.sql.Date dataDevReal) {
        String sqlBusca = "SELECT id_livro, data_prevista_devolucao FROM emprestimos WHERE id_emprestimo = ?";
        String sqlDevolucao = "UPDATE emprestimos SET data_real_devolucao = ?, status = 'Devolvido', multa = ? WHERE id_emprestimo = ?";
        String sqlSomaEstoque = "UPDATE livros SET quantidade = quantidade + 1 WHERE id_livro = ?";

        try (Connection conn = Conexao.conectar()) {
            conn.setAutoCommit(false);

            int idLivro = 0;
            java.sql.Date dataPrevista = null;

            try (PreparedStatement pstmBusca = conn.prepareStatement(sqlBusca)) {
                pstmBusca.setInt(1, idEmprestimo);
                try (ResultSet rs = pstmBusca.executeQuery()) {
                    if (rs.next()) {
                        idLivro = rs.getInt("id_livro");
                        dataPrevista = rs.getDate("data_prevista_devolucao"); // Corrigido
                    }
                }
            }

            // Cálculo automático da multa por atraso (R$ 2,00 por dia)
            double multa = 0;
            if (dataDevReal.after(dataPrevista)) {
                long diferencaEmMilissegundos = dataDevReal.getTime() - dataPrevista.getTime();
                long diasAtraso = diferencaEmMilissegundos / (1000 * 60 * 60 * 24);
                multa = diasAtraso * 2.00;
            }

            try (PreparedStatement pstmDev = conn.prepareStatement(sqlDevolucao);
                 PreparedStatement pstmEstoque = conn.prepareStatement(sqlSomaEstoque)) {
                
                pstmDev.setDate(1, dataDevReal);
                pstmDev.setDouble(2, multa);
                pstmDev.setInt(3, idEmprestimo);
                pstmDev.executeUpdate();

                pstmEstoque.setInt(1, idLivro);
                pstmEstoque.executeUpdate();

                conn.commit();
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        } catch (SQLException e) {
            throw new RuntimeException("Erro ao processar devolução: " + e.getMessage(), e);
        }
    }
}