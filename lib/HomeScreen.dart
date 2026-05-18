import 'package:flutter/material.dart';

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  final TextEditingController _billController = TextEditingController();
  final TextEditingController _peopleController = TextEditingController();

  double totalBill = 0.0;
  int numberOfPeople = 0;
  List<double> percentages = [];

  @override
  void dispose() {
    _billController.dispose();
    _peopleController.dispose();
    super.dispose();
  }

  void generateParticipants() {
    final bill = double.tryParse(_billController.text) ?? 0.0;
    final people = int.tryParse(_peopleController.text) ?? 0;

    if (bill <= 0 || people <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter valid bill amount and number of people'),
        ),
      );
      return;
    }

    setState(() {
      totalBill = bill;
      numberOfPeople = people;
      final equalShare = 100 / people;
      percentages = List.generate(people, (_) => equalShare);
    });
  }

  double get totalPercentage =>
      percentages.fold(0.0, (sum, value) => sum + value);

  double getAmountForPerson(int index) {
    if (index >= percentages.length) return 0;
    return totalBill * percentages[index] / 100;
  }

  void equalSplit() {
    if (numberOfPeople <= 0) return;

    setState(() {
      final equalShare = 100 / numberOfPeople;
      for (int i = 0; i < percentages.length; i++) {
        percentages[i] = equalShare;
      }
    });
  }

  void resetAll() {
    setState(() {
      _billController.clear();
      _peopleController.clear();
      totalBill = 0;
      numberOfPeople = 0;
      percentages = [];
    });
  }

  /// When one slider increases, others decrease proportionally
  /// so the total always remains exactly 100%.
  void updatePercentage(int index, double newValue) {
    if (percentages.length <= 1) {
      setState(() => percentages[index] = 100);
      return;
    }

    final oldValue = percentages[index];
    final difference = newValue - oldValue;

    setState(() {
      percentages[index] = newValue;

      final otherIndexes = List.generate(percentages.length, (i) => i)
          .where((i) => i != index)
          .toList();

      double totalOthers = 0;
      for (final i in otherIndexes) {
        totalOthers += percentages[i];
      }

      if (totalOthers <= 0) {
        final share = (100 - newValue) / otherIndexes.length;
        for (final i in otherIndexes) {
          percentages[i] = share;
        }
      } else {
        for (final i in otherIndexes) {
          final proportion = percentages[i] / totalOthers;
          percentages[i] -= difference * proportion;
          if (percentages[i] < 0) percentages[i] = 0;
        }
      }

      // Normalize to exactly 100%
      final sum = percentages.fold(0.0, (a, b) => a + b);
      final correction = 100 - sum;

      if (otherIndexes.isNotEmpty) {
        percentages[otherIndexes.first] += correction;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isValid =
        percentages.isNotEmpty && (totalPercentage - 100).abs() < 0.01;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bill Split Smart'),
        centerTitle: true,
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF0F172A),
                Color(0xFF1D4ED8),
                Color(0xFF38BDF8),
              ],
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFEFF6FF),
              Color(0xFFDBEAFE),
              Color(0xFFBFDBFE),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Input Card
                Card(
                  elevation: 8,
                  shadowColor: Colors.blue.withOpacity(0.15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        TextField(
                          controller: _billController,
                          keyboardType:
                          const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Total Bill Amount',
                            prefixIcon: Icon(Icons.currency_rupee),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _peopleController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Number of People',
                            prefixIcon: Icon(Icons.people_outline),
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: generateParticipants,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1D4ED8),
                              foregroundColor: Colors.white,
                              padding:
                              const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Generate Split'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                if (percentages.isNotEmpty) ...[
                  const SizedBox(height: 20),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: equalSplit,
                          icon: const Icon(Icons.balance),
                          label: const Text('Equal Split'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: resetAll,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reset'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Total Percentage Card
                  Card(
                    color: isValid
                        ? Colors.green.shade50
                        : Colors.orange.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            'Total Percentage: ${totalPercentage.toStringAsFixed(2)}%',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isValid
                                  ? Colors.green
                                  : Colors.orange,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isValid
                                ? 'Perfect! Total is exactly 100%.'
                                : 'Adjusting... total should be 100%.',
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Person Cards
                  ListView.builder(
                    shrinkWrap: true,
                    physics:
                    const NeverScrollableScrollPhysics(),
                    itemCount: numberOfPeople,
                    itemBuilder: (context, index) {
                      return Card(
                        margin:
                        const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(18),
                        ),
                        child: Padding(
                          padding:
                          const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment
                                    .spaceBetween,
                                children: [
                                  Text(
                                    'Person ${index + 1}',
                                    style:
                                    const TextStyle(
                                      fontSize: 18,
                                      fontWeight:
                                      FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '₹${getAmountForPerson(index).toStringAsFixed(2)}',
                                    style:
                                    const TextStyle(
                                      fontSize: 18,
                                      fontWeight:
                                      FontWeight.bold,
                                      color: Color(
                                          0xFF1D4ED8),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${percentages[index].toStringAsFixed(2)}%',
                                style: const TextStyle(
                                  fontWeight:
                                  FontWeight.w600,
                                ),
                              ),
                              Slider(
                                value:
                                percentages[index],
                                min: 0,
                                max: 100,
                                divisions: 1000,
                                activeColor:
                                const Color(
                                    0xFF1D4ED8),
                                label:
                                '${percentages[index].toStringAsFixed(1)}%',
                                onChanged: (value) =>
                                    updatePercentage(
                                        index, value),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}