import 'package:flutter/material.dart';

class SearchBarWidget extends StatefulWidget {
  const SearchBarWidget({super.key});

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).requestFocus(_focusNode); // open keyboard
      },
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12), // ✅ Small curved corners
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.15),
              spreadRadius: 2,
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                onTap: () {}, // keeps focus
                cursorColor: const Color(0xFF30C67C), // ✅ Green blinking cursor
                style: const TextStyle(fontSize: 16, color: Colors.black87),
                decoration: const InputDecoration(
                  hintText: "Search for a service",
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 16),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero, // ✅ Remove default padding
                  isDense: true, // ✅ Reduces the height of the TextField
                ),
              ),
            ),
            const SizedBox(width: 8), // ✅ Spacing between text and button
            // ✅ Search button aligned to same center line
            Container(
              height: 35,
              width: 35,
              alignment: Alignment.center, // ✅ Center the icon vertically
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  8,
                ), // ✅ Curved corners for button
                gradient: const LinearGradient(
                  colors: [Color(0xFF30C67C), Color(0xFF1CA56B)],
                  begin: Alignment.bottomLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Icon(Icons.search, color: Colors.white, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
