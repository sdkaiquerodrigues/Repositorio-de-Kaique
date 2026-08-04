package controller;

import dao.LivroDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import model.Livro;

@WebServlet("/LivroController")
public class LivroController extends HttpServlet {

    private final LivroDAO dao = new LivroDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String acao = request.getParameter("action");
        if (acao == null) acao = "listar";

        switch (acao) {
            case "listar":
                List<Livro> lista = dao.listarTodos();
                request.setAttribute("listaLivros", lista);
                request.getRequestDispatcher("livros.jsp").forward(request, response);
                break;

            case "excluir":
                int idExcluir = Integer.parseInt(request.getParameter("id"));
                try {
                    dao.excluir(idExcluir);
                } catch (Exception e) {
                    request.setAttribute("erro", "Não é possível excluir um livro vinculado a empréstimos ativos.");
                }
                response.sendRedirect("LivroController?action=listar");
                break;

            case "editar":
                int idEditar = Integer.parseInt(request.getParameter("id"));
                Livro l = dao.buscarPorId(idEditar);
                request.setAttribute("livroEditar", l);
                
                // Recarrega a lista para manter a visualização na tela
                request.setAttribute("listaLivros", dao.listarTodos());
                request.getRequestDispatcher("livros.jsp").forward(request, response);
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String acao = request.getParameter("action");

        if ("salvar".equals(acao)) {
            String idStr = request.getParameter("id_livro");
            String nome = request.getParameter("nome");
            String autor = request.getParameter("autor");
            String qtdStr = request.getParameter("quantidade");
            String faixaEtaria = request.getParameter("faixa_etaria");
            String categoria = request.getParameter("categoria");
            String anoStr = request.getParameter("ano_publicacao");

            // Validações de segurança obrigatórias no escopo do projeto
            if (nome == null || nome.trim().isEmpty() || autor == null || autor.trim().isEmpty() || qtdStr.trim().isEmpty()) {
                request.setAttribute("erro", "Campos obrigatórios (Nome, Autor, Quantidade) vazios!");
                request.setAttribute("listaLivros", dao.listarTodos());
                request.getRequestDispatcher("livros.jsp").forward(request, response);
                return;
            }

            int quantidade = Integer.parseInt(qtdStr);
            if (quantidade < 0) { // Validação de quantidade não negativa
                request.setAttribute("erro", "A quantidade em estoque não pode ser negativa!");
                request.setAttribute("listaLivros", dao.listarTodos());
                request.getRequestDispatcher("livros.jsp").forward(request, response);
                return;
            }

            Livro l = new Livro();
            l.setNome(nome);
            l.setAutor(autor);
            l.setQuantidade(quantidade);
            l.setFaixaEtaria(faixaEtaria);
            l.setCategoria(categoria.isEmpty() ? null : categoria);
            l.setAnoPublicacao(anoStr.isEmpty() ? 0 : Integer.parseInt(anoStr));

            if (idStr == null || idStr.isEmpty()) {
                dao.cadastrar(l); // Novo livro
            } else {
                l.setIdLivro(Integer.parseInt(idStr));
                dao.editar(l); // Atualização
            }
            response.sendRedirect("LivroController?action=listar");
        }
    }
}