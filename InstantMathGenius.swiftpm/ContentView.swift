import SwiftUI

enum GameState {
    case home
    case playing
    case paused
    case gameOver
}

struct ContentView: View {
    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("isSoundEnabled") private var isSoundEnabled = true
    @AppStorage("highestLevel") private var highestLevel = 1
    
    @State private var gameState: GameState = .home
    
    @State private var score = 0
    @State private var level = 1
    @State private var consecutiveCorrect = 0
    
    @State private var num1 = 0
    @State private var num2 = 0
    @State private var isAddition = true
    @State private var displayedAnswer = 0
    @State private var isEquationTrue = true
    
    @State private var progress: CGFloat = 1.0
    @State private var allocatedTime: TimeInterval = 3.0
    @State private var timeRemaining: TimeInterval = 3.0
    @State private var timerLastStarted: Date = Date()
    @State private var timeoutTask: Task<Void, Never>?
    
    var body: some View {
        ZStack {
            switch gameState {
            case .home:
                homeView
            case .playing, .paused:
                gameView
                    .blur(radius: gameState == .paused ? 8 : 0)
                
                if gameState == .paused {
                    pauseOverlay
                }
            case .gameOver:
                gameOverView
            }
        }
        .preferredColorScheme(isDarkMode ? .dark : .light)
        .animation(.easeInOut, value: isDarkMode)
    }
    
    // MARK: - Home View
    var homeView: some View {
        VStack(spacing: 40) {
            Text("Instant Math Genius")
                .font(.system(size: 48, weight: .black, design: .rounded))
                .multilineTextAlignment(.center)
                .padding(.top, 40)
            
            Spacer()
            
            Button(action: {
                withAnimation {
                    startGame()
                }
            }) {
                Text("Start Game")
                    .font(.title)
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(15)
            }
            .padding(.horizontal, 40)
            
            Spacer()
            
            VStack(spacing: 20) {
                Text("Settings")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                Toggle("Sound Effects", isOn: $isSoundEnabled)
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(10)
                
                Toggle("Dark Mode", isOn: $isDarkMode)
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(10)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
    }
    
    // MARK: - Game View
    var gameView: some View {
        VStack(spacing: 40) {
            // Top Bar
            HStack {
                Button(action: pauseGame) {
                    Image(systemName: "pause.circle.fill")
                        .font(.system(size: 36))
                        .foregroundColor(.blue)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("Score: \(score)")
                        .font(.title3)
                        .fontWeight(.bold)
                        .monospacedDigit()
                    Text("Level: \(level)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(10)
                .background(Capsule().fill(Color.blue.opacity(0.1)))
            }
            .padding(.horizontal)
            .padding(.top, 20)
            
            Spacer()
            
            // Equation
            let operatorStr = isAddition ? "+" : "-"
            Text("\(num1) \(operatorStr) \(num2) = \(displayedAnswer)?")
                .font(.system(size: 48, weight: .black, design: .rounded))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.5)
                .padding(.horizontal)
            
            // Progress Bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.gray.opacity(0.2))
                    Capsule()
                        .fill(Color.orange)
                        .frame(width: max(0, geo.size.width * progress))
                }
            }
            .frame(height: 20)
            .padding(.horizontal, 40)
            
            Spacer()
            
            // Buttons
            VStack(spacing: 20) {
                Button(action: { answer(userThinksTrue: true) }) {
                    Text("Correct")
                        .font(.title2)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(15)
                }
                .disabled(gameState != .playing)
                
                Button(action: { answer(userThinksTrue: false) }) {
                    Text("Incorrect")
                        .font(.title2)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(15)
                }
                .disabled(gameState != .playing)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
    }
    
    // MARK: - Pause Overlay
    var pauseOverlay: some View {
        ZStack {
            Color.black.opacity(0.4).ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("Paused")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                
                Button(action: resumeGame) {
                    Text("Continue")
                        .font(.title2)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(15)
                }
                
                Button(action: quitToHome) {
                    Text("Quit to Home")
                        .font(.title2)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(15)
                }
            }
            .padding(40)
            .background(Color(UIColor.systemBackground))
            .cornerRadius(20)
            .padding(30)
            .shadow(radius: 10)
        }
    }
    
    // MARK: - Game Over View
    var gameOverView: some View {
        VStack(spacing: 30) {
            Text("Game Over")
                .font(.system(size: 48, weight: .black, design: .rounded))
                .foregroundColor(.red)
            
            VStack(spacing: 10) {
                Text("Final Score: \(score)")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("Highest Level: \(highestLevel)")
                    .font(.title3)
                    .foregroundColor(.secondary)
            }
            .padding(.bottom, 20)
            
            HStack(spacing: 20) {
                Button(action: quitToHome) {
                    Text("Home")
                        .font(.title3)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.gray.opacity(0.2))
                        .foregroundColor(.primary)
                        .cornerRadius(15)
                }
                
                Button(action: {
                    withAnimation {
                        startGame()
                    }
                }) {
                    Text("Play Again")
                        .font(.title3)
                        .fontWeight(.bold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(15)
                }
            }
            .padding(.horizontal, 40)
        }
    }
    
    // MARK: - Game Logic
    
    func startGame() {
        score = 0
        level = 1
        consecutiveCorrect = 0
        gameState = .playing
        startRound()
    }
    
    func startRound() {
        timeoutTask?.cancel()
        
        let maxNumber = 5 + (level * 5)
        
        num1 = Int.random(in: 1...maxNumber)
        num2 = Int.random(in: 1...maxNumber)
        isAddition = Bool.random()
        isEquationTrue = Bool.random()
        
        if !isAddition && num2 > num1 {
            swap(&num1, &num2)
        }
        
        let actualAnswer = isAddition ? num1 + num2 : num1 - num2
        if isEquationTrue {
            displayedAnswer = actualAnswer
        } else {
            var offset = Int.random(in: 1...4)
            offset = Bool.random() ? offset : -offset
            displayedAnswer = actualAnswer + offset
            if displayedAnswer < 0 { displayedAnswer = actualAnswer + Int.random(in: 1...4) }
            if displayedAnswer == actualAnswer { displayedAnswer += 1 }
        }
        
        allocatedTime = (num1 >= 10 || num2 >= 10) ? 6.0 : 3.0
        timeRemaining = allocatedTime
        
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            progress = 1.0
        }
        
        startTimer()
    }
    
    func startTimer() {
        timeoutTask?.cancel()
        
        timerLastStarted = Date()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            withAnimation(.linear(duration: timeRemaining)) {
                progress = 0.0
            }
        }
        
        let timeToSleep = timeRemaining
        timeoutTask = Task {
            try? await Task.sleep(nanoseconds: UInt64(timeToSleep * 1_000_000_000))
            if !Task.isCancelled {
                await MainActor.run {
                    triggerGameOver()
                }
            }
        }
    }
    
    func answer(userThinksTrue: Bool) {
        if gameState != .playing { return }
        
        if userThinksTrue == isEquationTrue {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                score += 1
                consecutiveCorrect += 1
                if consecutiveCorrect >= 5 {
                    level += 1
                    consecutiveCorrect = 0
                }
            }
            if isSoundEnabled {
                // Future integration for AVFoundation sounds
            }
            startRound()
        } else {
            triggerGameOver()
        }
    }
    
    func pauseGame() {
        if gameState != .playing { return }
        
        timeoutTask?.cancel()
        
        let elapsed = Date().timeIntervalSince(timerLastStarted)
        timeRemaining = max(0, timeRemaining - elapsed)
        
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            progress = CGFloat(timeRemaining / allocatedTime)
        }
        
        withAnimation {
            gameState = .paused
        }
    }
    
    func resumeGame() {
        withAnimation {
            gameState = .playing
        }
        startTimer()
    }
    
    func quitToHome() {
        timeoutTask?.cancel()
        withAnimation {
            gameState = .home
        }
    }
    
    func triggerGameOver() {
        timeoutTask?.cancel()
        
        if level > highestLevel {
            highestLevel = level
        }
        
        withAnimation(.easeInOut(duration: 0.5)) {
            gameState = .gameOver
        }
    }
}
