                    const SizedBox(height: 8),
                    Text(
                      '$water ml consumed today',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () async {
                  await _firestoreService.addWaterIntake(250);
                },
                icon: const Icon(
                  Icons.add_circle,
                  color: Colors.blue,
                  size: 32,
                ),
              ),
            ],
          ),
        );
      },
    );
  }