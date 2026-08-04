package controller;

import dao.EmprestimoDAO;
import dao.LivroDAO;
import dao.UsuarioDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Date;
import model.Emprestimo;

@WebServlet("/EmprestimoController")
public class EmprestimoController extends HttpServlet {

    private final EmprestimoDAO dao = new EmprestimoDAO();
    private final UsuarioDAO usuarioDao = new UsuarioDAO();
    private final LivroDAO livroDao = new LivroDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String acao = request.getParameter("action");
        if (acao == null) {
            acao = "listar";
        }

        if ("listar".equals(acao)) {
            // Envia os dados necessários para popular os seletores da tela
            request.setAttribute("listaEmprestimos", dao.listarTodos());
            request.setAttribute("listaUsuarios", usuarioDao.listarTodos());
            request.setAttribute("listaLivros", livroDao.listarTodos());
            request.getRequestDispatcher("emprestimos.jsp").forward(request, response);
        } else if ("devolver".equals(acao)) {
            int id = Integer.parseInt(request.getParameter("id"));
            // Registra a devolução utilizando a data atual do sistema
            java.sql.Date dataAtual = new java.sql.Date(System.currentTimeMillis());
            dao.registrarDevolucao(id, dataAtual);
            response.sendRedirect("EmprestimoController?action=listar");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String acao = request.getParameter("action");

        if ("salvar".equals(acao)) {
            String idUsuarioStr = request.getParameter("id_usuario");
            String idLivroStr = request.getParameter("id_livro");
            String dataEmpStr = request.getParameter("data_emprestimo");
            String dataPrevStr = request.getParameter("data_devolucao_prevista");

            // VALIDAÇÃO BLINDADA: Evita o erro 500 se as datas vierem nulas ou vazias
            if (dataEmpStr == null || dataEmpStr.trim().isEmpty()
                    || dataPrevStr == null || dataPrevStr.trim().isEmpty()
                    || idUsuarioStr == null || idLivroStr == null) {

                // Em vez de quebrar o servidor, devolve uma mensagem amigável para a tela
                request.setAttribute("erro", "Por favor, preencha todos os campos e selecione as datas corretamente!");
                request.setAttribute("listaEmprestimos", dao.listarTodos());
                request.setAttribute("listaUsuarios", usuarioDao.listarTodos());
                request.setAttribute("listaLivros", livroDao.listarTodos());
                request.getRequestDispatcher("emprestimos.jsp").forward(request, response);
                return;
            }

            // Se passou pela validação, faz a conversão com segurança
            int idUsuario = Integer.parseInt(idUsuarioStr);
            int idLivro = Integer.parseInt(idLivroStr);

            Emprestimo emp = new Emprestimo();
            emp.setIdUsuario(idUsuario);
            emp.setIdLivro(idLivro);
            emp.setDataEmprestimo(Date.valueOf(dataEmpStr));
            emp.setDataDevolucaoPrevista(Date.valueOf(dataPrevStr));

            dao.registrarEmprestimo(emp);
            response.sendRedirect("EmprestimoController?action=listar");
        }
    }
}
