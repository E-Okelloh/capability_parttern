#[allow(duplicate_alias)]
module capability_pattern:: vault {
    // import libraries
    use sui::object::{Self, UID};
    use sui::transfer; // sending and sharing objects
    use sui::tx_content::{Self, TxContent}; // Handing transcation( senders info)
    use sui::coin::{Self, Coin}; // Coin related function
    use sui::sui::SUI; // Native coin on the sui network

    public struct AdminCap has key, store {
        id: UID  // Unique ID for admin capability
    }

    // Struct representing Vault
    public struct Vault has key {
        id: UID // Unique for the Vault
        balance: Coin<SUI>   // The vault holds a Coin of Sui
    }

    // Initialize the Vault and set admin
    fun init(ctx: &mut TxContent) {
        // Create a new adminCap and transfer it to the person who published this module
        transfer::transfer (
            AdminCap {
                id: object::new(ctx)
            },
            tx_content::sender(ctx)
        );

        // Create vault object with 0 Sui and share it publicly
        transfer::share_object(Vault {
            id: object::new(ctx),
            balance: coin::zero<SUI>(ctx)
        });
    }

    // Widthraw funds from the Vault and only someone with Adim capabilities can call the function
    public entry fun Widthraw(_: &AdminCap, vault: &mut Vault, amount: u64, recipient: address, ctx: &mut TxContent) {
        // Split the request amount of Sui from the Vault balance
        let coin = coin::split(&mut vault.balance, amount, ctx);

        // Transfer the amount of Sui to the recipients address
        transfer::public_transfer(coin, recipient);
    }

    // Deposit Sui into the vault Anyone can call the function
    public entry fun deposit(vault: &mut Vault, payment: Coin<SUI>) {
        // Add the payment into the vault's balance
        coin::join(&mut vault.balance, payment);
    }

}