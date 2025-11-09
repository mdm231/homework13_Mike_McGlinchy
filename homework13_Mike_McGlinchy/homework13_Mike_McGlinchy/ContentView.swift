//
//  ContentView.swift
//  homework13_Mike_McGlinchy
//
//  Created by Mike McGlinchy on 11/8/25.
//

import SwiftUI
import Foundation

// card struct is the model and represents a single card
struct Card: Identifiable {
    let id = UUID()
    let imageName: String
    var isCovered: Bool = true
    var isMatched: Bool = false
}

// The view model class-manages logic and state
class GameViewModel: ObservableObject {
    // @Published automatically notifies the view of any changes.
    @Published var cards: [Card] = []
    @Published var progressText: String = "Progress: 0%" //published property for progress text
    @Published var gameProgress: Float = 0.0 // published property for progress
    @Published var isGameOver: Bool = false // published property to track game over state

    // Track the indices of the currently flipped cards
    private var flippedCardIndices: [Int] = []
    // Keep track of total pairs for progress calculation
    private let totalPairs = 6

    // Initializes the view model and sets up initial cards
    init() {
        self.cards = createInitialCards()
    }

    // Creates initial set of cards for the game
    private func createInitialCards() -> [Card] {
        var initialCards: [Card] = []
        let cardImageNames = ["flower1", "flower2", "flower3", "flower4", "flower5", "flower6"] // 6 pairs

        for name in cardImageNames {
            initialCards.append(Card(imageName: name))
            initialCards.append(Card(imageName: name)) // Add a pair
        }

        return initialCards.shuffled() // Shuffle for randomness
    }

    // Handles the logic when a card is tapped
    func cardTapped(card: Card) {
        // Do not allow tapping a third card if two are already flipped
        if flippedCardIndices.count == 2 {
            return
        }
        // ------------------------------------

        // Find the index of the tapped card.
        if let tappedIndex = cards.firstIndex(where: { $0.id == card.id }) {
            // Do not act if the card is already matched or already flipped
            if cards[tappedIndex].isMatched || !cards[tappedIndex].isCovered {
                return
            }

            // Flip the card
            cards[tappedIndex].isCovered = false
            flippedCardIndices.append(tappedIndex)

            // Check for matches if two cards are flipped
            if flippedCardIndices.count == 2 {
                checkForMatch()
            }
        }
    }

    private func checkForMatch() {
        let index1 = flippedCardIndices[0]
        let index2 = flippedCardIndices[1]

        if cards[index1].imageName == cards[index2].imageName {
            // It's a match! Mark them as matched
            cards[index1].isMatched = true
            cards[index2].isMatched = true
            flippedCardIndices.removeAll() // Clear indices for next turn
            updateProgress() // Update progress on match
        } else {
            // Not a match. Use a delay to show the cards before flipping them back.
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                guard let self = self else { return }
                self.cards[index1].isCovered = true
                self.cards[index2].isCovered = true
                self.flippedCardIndices.removeAll() // Clear indices for next turn
            }
        }
    }
    
    // Function to update progress
      private func updateProgress() {
          let matchedCardsCount = cards.filter { $0.isMatched }.count
          // Each pair consists of two cards, so divide by 2 to get the number of matched pairs
          let matchedPairsCount = matchedCardsCount / 2
          
          // Calculate the progress as a float
          gameProgress = Float(matchedPairsCount) / Float(totalPairs)
          
          // Update the progress text string
          progressText = String(format: "Progress: %.0f%%", gameProgress * 100)
          
          // Check if the game is over
          if matchedPairsCount == totalPairs {
              isGameOver = true
          }
      }

    
      func resetGame() {
         cards = createInitialCards() // Recreate and shuffle cards
         gameProgress = 0.0
         updateProgress()
         isGameOver = false
         flippedCardIndices.removeAll()
      }
    
}

// Card View component
struct CardView: View {
    let card: Card

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(card.isCovered ? Color.blue : Color.white)
                .aspectRatio(contentMode: .fit)
                .shadow(radius: 5)

            if !card.isCovered && !card.isMatched {
                Image(card.imageName)
                    .resizable()
                    .scaledToFit()
                    .padding(5)
            } else if card.isMatched {
                Image(card.imageName)
                    .resizable()
                    .scaledToFit()
                    .padding(5)
                    .opacity(0.5) // Optional: fade out matched cards slightly
            }
        }
    }
}

// The main view for the game
struct ContentView: View {
    @StateObject private var viewModel = GameViewModel()
    // Using a grid layout for the cards
    let columns: [GridItem] = Array(repeating: .init(.flexible()), count: 4)

    var body: some View {
        VStack {
            Text("Memory Game") // Added "Memory Game" title
                .font(.largeTitle)
                .padding(.top)

            Text(viewModel.progressText) // Display progress text
                .font(.headline)
                .padding(.bottom, 10)

            ProgressView(value: viewModel.gameProgress) // Display progress bar
                .padding(.horizontal)

            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(viewModel.cards) { card in
                    CardView(card: card)
                        .onTapGesture {
                            viewModel.cardTapped(card: card)
                        }
                }
            }
            .padding()

            if viewModel.isGameOver {
                Text("Game Over! All pairs matched.")
                    .font(.title2)
                    .foregroundColor(.green)
                    .padding()
                
                Button("Play Again", role: .cancel) {
                    viewModel.resetGame()
                }
                .font(.title)             }

            Spacer()
        }
    }
}

#Preview {
    ContentView()
}
