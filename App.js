import React, { useState, useEffect, useRef } from 'react';
import { StyleSheet, Text, View, TouchableOpacity, TextInput, ScrollView } from 'react-native';
import { Audio } from 'expo-av';

export default function App() {
  const [alarmActive, setAlarmActive] = useState(false);
  const [currentQuestion, setCurrentQuestion] = useState(0);
  const [userAnswer, setUserAnswer] = useState('');
  const [correctAnswers, setCorrectAnswers] = useState(0);
  const [message, setMessage] = useState('');
  const soundRef = useRef(null);

  // Hiragana questions
  const hiraganaQuestions = [
    { question: "What is 'a' in Hiragana?", answer: 'あ' },
    { question: "What is 'ka' in Hiragana?", answer: 'か' },
    { question: "What is 'sa' in Hiragana?", answer: 'さ' },
    { question: "What is 'ta' in Hiragana?", answer: 'た' },
    { question: "What is 'na' in Hiragana?", answer: 'な' },
  ];

  // Python logic questions
  const pythonQuestions = [
    { question: "True or False: 10 > 5", answer: 'true' },
    { question: "True or False: 3 < 2", answer: 'false' },
    { question: "True or False: 5 == 5", answer: 'true' },
    { question: "True or False: 7 != 7", answer: 'false' },
    { question: "True or False: 8 >= 8", answer: 'true' },
  ];

  const getRandomQuestion = (type) => {
    const questions = type === 'hiragana' ? hiraganaQuestions : pythonQuestions;
    return questions[Math.floor(Math.random() * questions.length)];
  };

  const [question1] = useState(getRandomQuestion('hiragana'));
  const [question2] = useState(getRandomQuestion('python'));

  const startAlarm = async () => {
    try {
      // Stop any existing sound
      if (soundRef.current) {
        await soundRef.current.unloadAsync();
      }

      // Load and play alarm sound from URL
      const { sound } = await Audio.Sound.createAsync(
        { uri: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3' },
        { shouldPlay: true, isLooping: true, volume: 1.0 }
      );

      soundRef.current = sound;
      setAlarmActive(true);
      setCurrentQuestion(0);
      setCorrectAnswers(0);
      setMessage('Wake up! Answer the questions to stop the alarm!');
    } catch (error) {
      setMessage('Error playing alarm: ' + error.message);
    }
  };

  const stopAlarm = async () => {
    if (soundRef.current) {
      await soundRef.current.stopAsync();
      await soundRef.current.unloadAsync();
      soundRef.current = null;
    }
    setAlarmActive(false);
    setMessage('Alarm stopped! Good morning! 🌅');
  };

  const checkAnswer = () => {
    const currentQ = currentQuestion === 0 ? question1 : question2;
    const normalizedAnswer = userAnswer.trim().toLowerCase();
    const normalizedCorrect = currentQ.answer.toLowerCase();

    if (normalizedAnswer === normalizedCorrect) {
      const newCorrectAnswers = correctAnswers + 1;
      setCorrectAnswers(newCorrectAnswers);
      setMessage('✓ Correct!');
      setUserAnswer('');

      if (newCorrectAnswers === 2) {
        // Both questions answered correctly
        stopAlarm();
      } else {
        // Move to next question
        setCurrentQuestion(1);
        setMessage('✓ Correct! Now answer question 2...');
      }
    } else {
      setMessage('✗ Wrong answer! Try again.');
      setUserAnswer('');
    }
  };

  useEffect(() => {
    return () => {
      // Cleanup on unmount
      if (soundRef.current) {
        soundRef.current.unloadAsync();
      }
    };
  }, []);

  const getCurrentQuestion = () => {
    if (correctAnswers === 0) {
      return { ...question1, number: 1, type: 'Hiragana' };
    } else if (correctAnswers === 1) {
      return { ...question2, number: 2, type: 'Python Logic' };
    }
    return null;
  };

  const currentQ = getCurrentQuestion();

  return (
    <ScrollView contentContainerStyle={styles.container}>
      <View style={styles.header}>
        <Text style={styles.title}>⏰ VIBE RISE</Text>
        <Text style={styles.subtitle}>Wake Up Challenge</Text>
      </View>

      {!alarmActive ? (
        <View style={styles.startSection}>
          <TouchableOpacity style={styles.startButton} onPress={startAlarm}>
            <Text style={styles.startButtonText}>START ALARM</Text>
          </TouchableOpacity>
          <Text style={styles.instructions}>
            When the alarm starts, you must answer 2 questions correctly:{'\n\n'}
            1. Japanese Hiragana{'\n'}
            2. Python Logic
          </Text>
        </View>
      ) : (
        <View style={styles.questionSection}>
          <View style={styles.progressBar}>
            <View style={[styles.progressDot, correctAnswers >= 1 && styles.progressDotActive]} />
            <View style={styles.progressLine} />
            <View style={[styles.progressDot, correctAnswers >= 2 && styles.progressDotActive]} />
          </View>

          <Text style={styles.questionLabel}>
            Question {currentQ?.number} - {currentQ?.type}
          </Text>

          <Text style={styles.questionText}>{currentQ?.question}</Text>

          <TextInput
            style={styles.input}
            value={userAnswer}
            onChangeText={setUserAnswer}
            placeholder="Type your answer..."
            placeholderTextColor="#39ff1466"
            autoCapitalize="none"
            autoCorrect={false}
          />

          <TouchableOpacity style={styles.submitButton} onPress={checkAnswer}>
            <Text style={styles.submitButtonText}>SUBMIT</Text>
          </TouchableOpacity>

          {message && (
            <Text style={styles.message}>{message}</Text>
          )}
        </View>
      )}

      {message && !alarmActive && (
        <Text style={styles.statusMessage}>{message}</Text>
      )}
    </ScrollView>
  );
}

const styles = StyleSheet.create({
  container: {
    flexGrow: 1,
    backgroundColor: '#000000',
    alignItems: 'center',
    justifyContent: 'center',
    padding: 20,
  },
  header: {
    alignItems: 'center',
    marginBottom: 40,
  },
  title: {
    fontSize: 48,
    fontWeight: 'bold',
    color: '#39ff14',
    marginBottom: 10,
    textShadowColor: '#39ff14',
    textShadowOffset: { width: 0, height: 0 },
    textShadowRadius: 10,
  },
  subtitle: {
    fontSize: 18,
    color: '#39ff14',
    opacity: 0.8,
  },
  startSection: {
    alignItems: 'center',
    width: '100%',
  },
  startButton: {
    backgroundColor: '#39ff14',
    paddingVertical: 25,
    paddingHorizontal: 60,
    borderRadius: 15,
    marginBottom: 30,
    shadowColor: '#39ff14',
    shadowOffset: { width: 0, height: 0 },
    shadowOpacity: 0.8,
    shadowRadius: 15,
    elevation: 10,
  },
  startButtonText: {
    fontSize: 28,
    fontWeight: 'bold',
    color: '#000000',
  },
  instructions: {
    fontSize: 16,
    color: '#39ff14',
    textAlign: 'center',
    lineHeight: 24,
    opacity: 0.9,
  },
  questionSection: {
    width: '100%',
    alignItems: 'center',
  },
  progressBar: {
    flexDirection: 'row',
    alignItems: 'center',
    marginBottom: 30,
  },
  progressDot: {
    width: 20,
    height: 20,
    borderRadius: 10,
    borderWidth: 2,
    borderColor: '#39ff14',
    backgroundColor: 'transparent',
  },
  progressDotActive: {
    backgroundColor: '#39ff14',
  },
  progressLine: {
    width: 60,
    height: 2,
    backgroundColor: '#39ff14',
    marginHorizontal: 10,
  },
  questionLabel: {
    fontSize: 14,
    color: '#39ff14',
    opacity: 0.7,
    marginBottom: 10,
    textTransform: 'uppercase',
    letterSpacing: 1,
  },
  questionText: {
    fontSize: 24,
    color: '#39ff14',
    textAlign: 'center',
    marginBottom: 30,
    fontWeight: 'bold',
  },
  input: {
    width: '100%',
    backgroundColor: '#1a1a1a',
    borderWidth: 2,
    borderColor: '#39ff14',
    borderRadius: 10,
    padding: 20,
    fontSize: 20,
    color: '#39ff14',
    marginBottom: 20,
    textAlign: 'center',
  },
  submitButton: {
    backgroundColor: '#39ff14',
    paddingVertical: 20,
    paddingHorizontal: 50,
    borderRadius: 10,
    marginBottom: 20,
    width: '100%',
    alignItems: 'center',
  },
  submitButtonText: {
    fontSize: 24,
    fontWeight: 'bold',
    color: '#000000',
  },
  message: {
    fontSize: 18,
    color: '#39ff14',
    textAlign: 'center',
    marginTop: 10,
  },
  statusMessage: {
    fontSize: 20,
    color: '#39ff14',
    textAlign: 'center',
    marginTop: 20,
  },
});
