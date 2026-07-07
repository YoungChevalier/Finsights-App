import 'package:flutter/material.dart';
import '../models/quest.dart';

class QuestScreen extends StatefulWidget {
  const QuestScreen({Key? key}) : super(key: key);

  @override
  _QuestScreenState createState() => _QuestScreenState();
}

class _QuestScreenState extends State<QuestScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Mock data representing the state fetched from the backend
  List<Quest> activeQuests = [
    Quest(
      id: "uq1",
      templateId: "q_streak_saver",
      name: "Streak Saver",
      description: "Maintain a 7-day app check-in streak.",
      durationDays: 7,
      reward: {"xp": 500, "coins": 100},
      status: "ACTIVE",
      progress: 0.4, // 40% complete
    ),
  ];

  List<Quest> suggestedQuests = [
    Quest(
      id: "",
      templateId: "q_no_spend_sat",
      name: "No-Spend Saturday",
      description: "Spend ₹0 this coming Saturday.",
      durationDays: 3,
      reward: {"xp": 300, "coins": 50, "badge": "Weekend Warrior"},
      status: "SUGGESTED",
      progress: 0.0,
    ),
  ];

  List<Quest> completedQuests = [
    Quest(
      id: "uq2",
      templateId: "q_crypto_curious",
      name: "Crypto Curious",
      description: "Read the Crypto Basics lesson.",
      durationDays: 2,
      reward: {"xp": 200, "coins": 20},
      status: "COMPLETED",
      progress: 1.0,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _acceptQuest(Quest quest) {
    // Mock calling POST /quests/{template_id}/accept
    setState(() {
      suggestedQuests.remove(quest);
      activeQuests.add(Quest(
        id: "uq_new",
        templateId: quest.templateId,
        name: quest.name,
        description: quest.description,
        durationDays: quest.durationDays,
        reward: quest.reward,
        status: "ACTIVE",
        progress: 0.0,
      ));
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Accepted Quest: ${quest.name}!')),
    );
  }

  Widget _buildQuestCard(Quest quest, {bool isSuggested = false}) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  quest.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                if (quest.status == "COMPLETED")
                  const Icon(Icons.check_circle, color: Colors.green)
              ],
            ),
            const SizedBox(height: 8),
            Text(quest.description, style: const TextStyle(color: Colors.black87)),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.star, size: 16, color: Colors.amber),
                const SizedBox(width: 4),
                Text('${quest.reward['xp']} XP', style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(width: 16),
                const Icon(Icons.monetization_on, size: 16, color: Colors.amber),
                const SizedBox(width: 4),
                Text('${quest.reward['coins']} Coins', style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 16),
            if (isSuggested)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _acceptQuest(quest),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
                  child: const Text('Accept Quest'),
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LinearProgressIndicator(
                    value: quest.progress,
                    backgroundColor: Colors.grey.shade200,
                    color: quest.progress == 1.0 ? Colors.green : Colors.deepPurple,
                    minHeight: 8,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${(quest.progress * 100).toInt()}% Completed',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quests & Challenges'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'Suggested'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // ACTIVE TAB
          ListView.builder(
            itemCount: activeQuests.length,
            itemBuilder: (context, index) => _buildQuestCard(activeQuests[index]),
          ),
          // SUGGESTED TAB
          ListView.builder(
            itemCount: suggestedQuests.length,
            itemBuilder: (context, index) => _buildQuestCard(suggestedQuests[index], isSuggested: true),
          ),
          // COMPLETED TAB
          ListView.builder(
            itemCount: completedQuests.length,
            itemBuilder: (context, index) => _buildQuestCard(completedQuests[index]),
          ),
        ],
      ),
    );
  }
}
