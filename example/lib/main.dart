                      Text(
                        isConnected ? 'ချိတ်ဆက်ထားသည်' : 'ချိတ်ဆက်ရန်',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'အခြေအနေ: ${v2rayStatus.state}',
                style: TextStyle(
                  color: isConnected ? Colors.greenAccent : Colors.white70,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  itemCount: filteredServers.length,
                  itemBuilder: (context, index) {
                    final server = filteredServers[index];
                    final isSelected = servers[selectedServerIndex] == server;
                    return Card(
                      color: isSelected
                          ? const Color(0xFF1F2A44)
                          : const Color(0xFF151C2C),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected
                              ? const Color(0xFF4FC3F7)
                              : Colors.transparent,
                        ),
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.dns, color: Color(0xFF4FC3F7)),
                        title: Text(
                          server.name,
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          server.isPremium ? 'PREMIUM' : 'အခမဲ့',
                          style: const TextStyle(color: Colors.white54),
                        ),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle, color: Color(0xFF4FC3F7))
                            : null,
                        onTap: () {
                          setState(() {
                            selectedServerIndex = servers.indexOf(server);
                          });
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
  }
}
