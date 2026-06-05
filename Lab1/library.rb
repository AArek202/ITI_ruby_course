require 'json'

class Book
  attr_accessor :title, :author, :isbn, :count

  def initialize(title, author, isbn, count = 1)
    @title = title
    @author = author
    @isbn = isbn
    @count = count
  end

  def to_h
    {
      title: @title,
      author: @author,
      isbn: @isbn,
      count: @count
    }
  end
end

class Inventory
  FILE_NAME = 'books.json'

  def initialize
    @books = load_books
  end

  def list_books
    if @books.empty?
      puts 'No books to show.'
      return
    end

    sorted_books = @books.sort_by { |book| book.isbn.to_i }

    sorted_books.each do |book|
      puts "Title: #{book.title}"
      puts "Author: #{book.author}"
      puts "ISBN: #{book.isbn}"
      puts "Count: #{book.count}"
    end
  end

  def search(field, value)
    if !valid_search_field?(field)
      puts 'Invalid search field! Use :title, :author, or :isbn.'
      return
    end

    if invalid_input?(value)
      puts 'Search value cannot be empty.'
      return
    end

    required_book = @books.find { |book| book.send(field).to_s == value.to_s }

    if required_book
      puts "Found the book:"
      puts "Title: #{required_book.title}"
      puts "Author: #{required_book.author}"
      puts "ISBN: #{required_book.isbn}"
      puts "Count: #{required_book.count}"
    else
      puts 'Book not found!'
    end
  end

  def add_book(book)
    unless valid_book_data?(book)
      puts 'Invalid input! Title, author, and ISBN are required.'
      return
    end

    existing_book = @books.find { |b| b.isbn == book.isbn }

    if existing_book
      existing_book.count += 1
      existing_book.title = book.title
      existing_book.author = book.author
      puts 'Book already exists. Count increased and details updated.'
    else
      @books << book
      puts 'Book added successfully!'
    end

    save_books
  end

  def remove_book(isbn)
    if invalid_input?(isbn)
      puts 'Invalid input! ISBN cannot be empty.'
      return
    end

    original_length = @books.length
    removed = @books.reject! { |book| book.isbn == isbn }


        if removed.nil? || @books.length == original_length
            puts 'Book Not Found!'
            return
        else
            save_books
            puts 'Book was Removed Successfully!'
        end

  end

  private

  def invalid_input?(value)
    value.nil? || value.to_s.strip.empty?
  end

  def valid_book_data?(book)
    return false if book.nil?
    return false if invalid_input?(book.title)
    return false if invalid_input?(book.author)
    return false if invalid_input?(book.isbn)

    true
  end

  def valid_search_field?(field)
    [:title, :author, :isbn].include?(field)
  end

  def save_books
    data = @books.map(&:to_h)
    File.write(FILE_NAME, JSON.pretty_generate(data))
  end

  def load_books
    return [] unless File.exist?(FILE_NAME)

    content = File.read(FILE_NAME).strip
    return [] if content.empty?

    data = JSON.parse(content)

    data.map do |book_data|
      Book.new(
        book_data['title'],
        book_data['author'],
        book_data['isbn'],
        book_data['count'] || 1
      )
    end
    
end

inventory = Inventory.new

inventory.add_book(Book.new("Clean Code", "Robert C. Martin", "9780132350884"))
inventory.add_book(Book.new("Clean Code", "Robert Martin", "9780132350884"))
inventory.add_book(Book.new("The Pragmatic Programmer", "Andrew Hunt", "9780201616224"))

inventory.list_books

# inventory.search(:title, "Clean Code")
# inventory.search(:author, "Andrew Hunt")
# inventory.search(:isbn, "9780201616224")


# inventory.remove_book("9780132350884")
# inventory.list_books