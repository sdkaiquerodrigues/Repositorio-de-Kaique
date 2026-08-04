package model;

public class Livro {
    
    // Atributos baseados nos campos do banco de dados [cite: 108, 109, 110, 111, 112, 113, 114, 115]
    private int idLivro;
    private String nome;
    private String autor;
    private int quantidade;
    private String faixaEtaria;
    private String categoria;
    private int anoPublicacao;

    // Construtor vazio
    public Livro() {
    }

    // Construtor completo
    public Livro(int idLivro, String nome, String autor, int quantidade, String faixaEtaria, String categoria, int anoPublicacao) {
        this.idLivro = idLivro;
        this.nome = nome;
        this.autor = autor;
        this.quantidade = quantidade;
        this.faixaEtaria = faixaEtaria;
        this.categoria = categoria;
        this.anoPublicacao = anoPublicacao;
    }

    // ==========================================
    // GETTERS E SETTERS
    // ==========================================

    public int getIdLivro() {
        return idLivro;
    }

    public void setIdLivro(int idLivro) {
        this.idLivro = idLivro;
    }

    public String getNome() {
        return nome;
    }

    public void setNome(String nome) {
        this.nome = nome;
    }

    public String getAutor() {
        return autor;
    }

    public void setAutor(String autor) {
        this.autor = autor;
    }

    public int getQuantidade() {
        return quantidade;
    }

    public void setQuantidade(int quantidade) {
        this.quantidade = quantidade;
    }

    public String getFaixaEtaria() {
        return faixaEtaria;
    }

    public void setFaixaEtaria(String faixaEtaria) {
        this.faixaEtaria = faixaEtaria;
    }

    public String getCategoria() {
        return categoria;
    }

    public void setCategoria(String categoria) {
        this.categoria = categoria;
    }

    public int getAnoPublicacao() {
        return anoPublicacao;
    }

    public void setAnoPublicacao(int anoPublicacao) {
        this.anoPublicacao = anoPublicacao;
    }
}