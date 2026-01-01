import 'package:flutter/material.dart';

class Flashcard {
  final String question;
  final String answer;

  Flashcard({required this.question, required this.answer});
}

class FlashcardPage extends StatefulWidget {
  final List<Flashcard> flashcards;
  final String subjectName;
  final String materialTitle;

  const FlashcardPage({
    super.key,
    required this.flashcards,
    required this.subjectName,
    required this.materialTitle,
  });

  @override
  State<FlashcardPage> createState() => _FlashcardPageState();
}

class _FlashcardPageState extends State<FlashcardPage>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  int currentIndex = 0;
  bool showAnswer = false;

  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _flipController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _flipAnimation = Tween<double>(begin: 0, end: 1).animate(_flipController);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _flipController.dispose();
    super.dispose();
  }

  void _flipCard() {
    if (showAnswer) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() {
      showAnswer = !showAnswer;
    });
  }

  void _nextCard() {
    if (currentIndex < widget.flashcards.length - 1) {
      _pageController.nextPage(
          duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    }
  }

  void _prevCard() {
    if (currentIndex > 0) {
      _pageController.previousPage(
          duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    }
  }

  void _shuffleCards() {
    setState(() {
      widget.flashcards.shuffle();
      currentIndex = 0;
      showAnswer = false;
      _flipController.reset();
      _pageController.jumpToPage(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepPurple[50],
      appBar: AppBar(
        title: Text("${widget.subjectName} - ${widget.materialTitle}"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          const SizedBox(height: 16),
          Text(
            "Flashcard ${currentIndex + 1}/${widget.flashcards.length}",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.flashcards.length,
              onPageChanged: (index) {
                setState(() {
                  currentIndex = index;
                  showAnswer = false;
                  _flipController.reset();
                });
              },
              itemBuilder: (context, index) {
                final flashcard = widget.flashcards[index];
                return Center(
                  child: GestureDetector(
                    onTap: _flipCard,
                    child: AnimatedBuilder(
                      animation: _flipAnimation,
                      builder: (context, child) {
                        double angle = _flipAnimation.value * 3.1416;
                        if (angle > 3.1416 / 2) {
                          angle = 3.1416 - angle; // prevent upside down
                        }
                        return Transform(
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001)
                            ..rotateY(angle),
                          alignment: Alignment.center,
                          child: Container(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 20),
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.deepPurple[100],
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.15),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                showAnswer
                                    ? flashcard.answer
                                    : flashcard.question,
                                style: const TextStyle(
                                    fontSize: 22, fontWeight: FontWeight.w600),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios),
                onPressed: _prevCard,
              ),
              ElevatedButton(
                onPressed: _shuffleCards,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                ),
                child: const Text("Shuffle"),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios),
                onPressed: _nextCard,
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
