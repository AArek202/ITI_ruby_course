module Logger

    LOG_FILE = "app.log"

    def log_info(message)
        write_log("info", message)
    end

    def log_error(message)
        write_log("error", message)
    end

    def log_warning(message)
        write_log("warning", message)
    end

    private

    def write_log(type,message)
        File.open(LOG_FILE, "a") do |file|
            file.puts "#{Time.now.iso8601} -- #{type} -- #{message}"
        end
    end

end

class User

    attr_reader :name
    attr_accessor :balance

    def initialize(name, balance)
        @name = name
        @balance = balance
    end

    def update_balance(value)
        if @balance + value < 0
            raise "Not Enough Balance!"
        else
            @balance += value
        end
    end

end


class Transaction

    attr_reader :user, :value

    def initialize(user,value)
        @user = user
        @value = value
    end

    def to_s
        "User #{user.name} transaction with value #{value}"
    end

end


class Bank
    def process_transactions(transactions)
        raise NotImplementedError, "process_transactions must be implemented"
    end
end

class AlexBank < Bank
    
    include Logger

    def initialize(users)
        @users = users
    end

    def process_transactions(transactions, &block)
        log_info("Processing Transactions #{transactions.map(&:to_s).join(', ')}...")

        transactions.each do |transaction|
            unless @users.include?(transaction.user)
                raise "User #{transaction.user.name} is not in the Bank's DB"
            end

            transaction.user.update_balance(transaction.value)

            log_info("#{transaction} was a success!")

            if transaction.user.balance == 0
                log_warning("#{transaction.user.name} has 0 balance")
            end

            block.call("success", transaction)

            rescue => e
                log_error("#{transaction} failed with message #{e.message}")
                block.call("failure", transaction, e.message)
        end
    end
end


users = [
    User.new("Ali", 200),
    User.new("Peter", 500),
    User.new("Manda", 100)
]

outside_bank_users = [
    User.new("Menna", 400)
]

transactions = [
    Transaction.new(users[0], -20),
    Transaction.new(users[0], -30),
    Transaction.new(users[0], -50),
    Transaction.new(users[0], -100),
    Transaction.new(users[0], -100),
    Transaction.new(outside_bank_users[0], -100)
]

bank = AlexBank.new(users)

bank.process_transactions(transactions) do |status, transaction, reason = nil|
    if status == "success"
        puts "Call endpoint for success of #{transaction}"
    else
        puts "Call endpoint for failure of #{transaction} with reason #{reason}"
    end
end