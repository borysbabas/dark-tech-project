import 'package:material_ui/material_ui.dart';

class FingerCommand {
  const FingerCommand(this.label, this.icon, this.command);
  final String label; // text on the button
  final IconData icon;
  final String command; // what gets sent to the module
}

// The command strings are placeholders. Replace them with what your device expects.
const fingerCommands = [
  FingerCommand('Wijsvinger', Icons.looks_one, 'F1\n'),
  FingerCommand('Middelvinger', Icons.looks_two, 'F2\n'),
  FingerCommand('Ring + pink', Icons.looks_3, 'F3\n'),
  FingerCommand('Los', Icons.pan_tool, 'RELEASE\n'),
];

// The button with this command is drawn in orange.
const releaseCommand = 'RELEASE\n';