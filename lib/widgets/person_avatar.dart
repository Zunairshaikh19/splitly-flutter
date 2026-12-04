import 'package:flutter/material.dart';

import '../data/models/person.dart';

class PersonAvatar extends StatelessWidget {
  const PersonAvatar({super.key, required this.person, this.size = 40});

  final Person person;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [person.color, Color.lerp(person.color, Colors.black, 0.25)!],
        ),
      ),
      child: Text(
        person.initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.36,
        ),
      ),
    );
  }
}

/// Overlapping row of avatars, like a group's member list.
class AvatarStack extends StatelessWidget {
  const AvatarStack({
    super.key,
    required this.people,
    this.size = 28,
    this.max = 4,
  });

  final List<Person> people;
  final double size;
  final int max;

  @override
  Widget build(BuildContext context) {
    final shown = people.take(max).toList();
    final extra = people.length - shown.length;
    final bg = Theme.of(context).cardTheme.color ?? Colors.white;
    final overlap = size * 0.65;
    final count = shown.length + (extra > 0 ? 1 : 0);
    return SizedBox(
      height: size + 4,
      width: count == 0 ? 0 : overlap * (count - 1) + size + 4,
      child: Stack(
        children: [
          for (var i = 0; i < shown.length; i++)
            Positioned(
              left: i * overlap,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: PersonAvatar(person: shown[i], size: size),
              ),
            ),
          if (extra > 0)
            Positioned(
              left: shown.length * overlap,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                child: CircleAvatar(
                  radius: size / 2,
                  child: Text('+$extra',
                      style: TextStyle(fontSize: size * 0.35)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
