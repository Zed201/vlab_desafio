# db/seeds.rb

puts "Limpando o banco de dados..."
# Ordem importante por causa das dependências
Video.destroy_all
Article.destroy_all
Book.destroy_all
Material.destroy_all
Author.destroy_all
User.destroy_all

puts "Criando usuários..."

# Criar usuário admin
admin = User.create!(
  email: "admin@vlab.com",
  password: "admin123",
  password_confirmation: "admin123",
  role: :admin
)

# Criar usuários comuns
user1 = User.create!(
  email: "joao@email.com",
  password: "senha123",
  password_confirmation: "senha123",
  role: :user
)

user2 = User.create!(
  email: "maria@email.com",
  password: "senha123",
  password_confirmation: "senha123",
  role: :user
)

puts "Criando autores..."

# Autores do tipo pessoa
autor1 = Author.create!(
  author_type: :person,
  name: "Carlos Drummond de Andrade",
  birth_date: "1902-10-31",
  city: "Itabira"
)

autor2 = Author.create!(
  author_type: :person,
  name: "Clarice Lispector",
  birth_date: "1920-12-10",
  city: "Chechelnyk"
)

autor3 = Author.create!(
  author_type: :person,
  name: "Stephen King",
  birth_date: "1947-09-21",
  city: "Portland"
)

# Autores do tipo instituição
instituicao1 = Author.create!(
  author_type: :institution,
  name: "Universidade de São Paulo",
  city: "São Paulo"
)

instituicao2 = Author.create!(
  author_type: :institution,
  name: "MIT Press",
  city: "Cambridge"
)

puts "Criando materiais..."

# Materiais no status rascunho
material1 = Material.create!(
  title: "A Rosa do Povo",
  description: "Coletânea de poemas modernistas brasileiros",
  status: "rascunho",
  author: autor1,
  user_creator: user1
)

material2 = Material.create!(
  title: "A Hora da Estrela",
  description: "Romance psicológico da literatura brasileira",
  status: "rascunho",
  author: autor2,
  user_creator: user2
)

# Materiais no status publicado
material3 = Material.create!(
  title: "It: A Coisa",
  description: "Romance de terror sobre um palhaço assassino",
  status: "publicado",
  author: autor3,
  user_creator: admin
)

material4 = Material.create!(
  title: "Pesquisa em Inteligência Artificial",
  description: "Estudo sobre machine learning e redes neurais",
  status: "publicado",
  author: instituicao1,
  user_creator: user1
)

# Materiais no status arquivado
material5 = Material.create!(
  title: "Revista Científica de Física",
  description: "Publicação trimestral sobre avanços na física teórica",
  status: "arquivado",
  author: instituicao2,
  user_creator: admin
)

puts "Criando livros..."

Book.create!(
  material: material1,
  isbn: "9788535909556",
  page_count: 256
)

Book.create!(
  material: material3,
  isbn: "9788599296385",
  page_count: 1104
)

puts "Criando artigos..."

Article.create!(
  material: material4,
  doi: "10.1145/3442188.3445922"
)

Article.create!(
  material: material2,
  doi: "10.1590/0101-3174.2022.v45.n2.05.p127"
)

puts "Criando vídeos..."

Video.create!(
  material: material5,
  duration_min: 45
)

# Criar mais alguns vídeos
material6 = Material.create!(
  title: "Documentário sobre Literatura Brasileira",
  description: "Documentário explorando autores brasileiros do século XX",
  status: "publicado",
  author: autor1,
  user_creator: user2
)

Video.create!(
  material: material6,
  duration_min: 120
)

puts "Criando dados de teste adicionais..."

# Mais livros
material7 = Material.create!(
  title: "A Paixão Segundo G.H.",
  description: "Romance existencialista de Clarice Lispector",
  status: "publicado",
  author: autor2,
  user_creator: admin
)

Book.create!(
  material: material7,
  isbn: "9786556661067",
  page_count: 192
)

# Mais artigos
material8 = Material.create!(
  title: "Inteligência Artificial na Educação",
  description: "Análise do uso de IA em ambientes educacionais",
  status: "rascunho",
  author: instituicao1,
  user_creator: user1
)

Article.create!(
  material: material8,
  doi: "10.1007/s40593-021-00268-w"
)

puts "Seed finalizado com sucesso!"
puts "=" * 50
puts "Resumo dos dados criados:"
puts "- Users: #{User.count} (Admin: #{User.admin.count}, Users: #{User.user.count})"
puts "- Authors: #{Author.count} (Pessoas: #{Author.where(author_type: :person).count}, Instituições: #{Author.where(author_type: :institution).count})"
puts "- Materials: #{Material.count} (Rascunho: #{Material.where(status: 'rascunho').count}, Publicado: #{Material.where(status: 'publicado').count}, Arquivado: #{Material.where(status: 'arquivado').count})"
puts "- Books: #{Book.count}"
puts "- Articles: #{Article.count}"
puts "- Videos: #{Video.count}"
puts "=" * 50
puts "Credenciais para teste:"
puts "Admin: admin@vlab.com / admin123"
puts "Usuário 1: joao@email.com / senha123"
puts "Usuário 2: maria@email.com / senha123"
