import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:vocab_trainer_app/misc/db_helper.dart';
import 'package:vocab_trainer_app/misc/notification_service.dart';
import 'package:vocab_trainer_app/models/language_tracker.dart';
import 'package:vocab_trainer_app/models/term.dart';
import 'package:vocab_trainer_app/models/term_set.dart';

class TermListModel with ChangeNotifier {
  final List<Term> terms = List.empty(growable: true);
  final List<TermSet> sets = List.empty(growable: true);
  final LanguageTracker usageTracker = LanguageTracker();
  final DBHelper db = DBHelper();
  bool _useDarkTheme = false;

  bool get useDarkTheme => _useDarkTheme;

  void _resyncReminders() {
    unawaited(NotificationService().syncUpcomingReminders(terms: terms));
  }

  void setDarkTheme(bool enabled) {
    if (_useDarkTheme == enabled) return;
    _useDarkTheme = enabled;
    notifyListeners();
  }

  TermListModel();

  Future<void> loadTerms() async {
    final foundSets = await db.getAllSets();
    final foundTerms = await db.getAllTerms();
    debugPrint("Adding ${foundSets.length} sets and ${foundTerms.length} terms from DB");
    sets
      ..clear()
      ..addAll(foundSets);
    terms.clear();
    usageTracker.clear();
    terms.addAll(foundTerms);
    for (final term in foundTerms) {
      usageTracker.addTerm(term);
    }
    notifyListeners();
    _resyncReminders();
  }

  void add(Term newTerm) {
    terms.add(newTerm);
    usageTracker.addTerm(newTerm);
    notifyListeners();
    _resyncReminders();
  }

  void addAll(List<Term> newTerms) {
    terms.addAll(newTerms);
    for (final term in newTerms) {
      usageTracker.addTerm(term);
    }
    notifyListeners();
    _resyncReminders();
  }

  void clear() {
    terms.clear();
    usageTracker.clear();
    notifyListeners();
    _resyncReminders();
  }

  bool remove(Term aTerm) {
    bool success = terms.remove(aTerm);
    if (success) {
      usageTracker.removeTerm(aTerm);
      notifyListeners();
      _resyncReminders();
    }
    return success;
  }

  Term? removeAt(int index) {
    if (index >= terms.length) return null;

    Term removed = terms.removeAt(index);
    usageTracker.removeTerm(removed);

    notifyListeners();
    _resyncReminders();
    return removed;
  }

  void updateTerm(Term anUpdatedTerm) {
    for (int i = 0; i < terms.length; i++) {
      if (terms[i].id == anUpdatedTerm.id) {
        terms[i] = anUpdatedTerm;
        rebuildLanguageTracker();
        _resyncReminders();
        return;
      }
    }
  }

  void rebuildLanguageTracker() {
    usageTracker.clear();
    for (final term in terms) {
      usageTracker.addTerm(term);
    }
    notifyListeners();
  }

  void resetTermWaits() {
    for (final term in terms) {
      term.scheduleIndex = 0;
    }
    notifyListeners();
    _resyncReminders();
  }

  List<String> getNMostRecent(int n) {
    return usageTracker.getNMostRecent(n);
  }

  // --- Set / Tag management ---

  Future<TermSet> createSet(String name) async {
    final created = await db.insertSet(name);
    if (!sets.contains(created)) {
      sets.add(created);
      sets.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      notifyListeners();
    }
    return created;
  }

  Future<bool> renameSet(int setId, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return false;
    final duplicate = sets.any(
      (s) => s.id != setId && s.name.toLowerCase() == trimmed.toLowerCase(),
    );
    if (duplicate) return false;
    final success = await db.renameSet(setId, trimmed);
    if (success) {
      for (final s in sets) {
        if (s.id == setId) {
          s.name = trimmed;
          break;
        }
      }
      sets.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      notifyListeners();
    }
    return success;
  }

  Future<bool> deleteSet(int setId) async {
    final success = await db.deleteSet(setId);
    if (success) {
      sets.removeWhere((s) => s.id == setId);
      for (final term in terms) {
        term.setIds.remove(setId);
      }
      notifyListeners();
    }
    return success;
  }

  Future<void> updateTermSets(Term term, Set<int> newSetIds) async {
    await db.setLinksForTerm(term.id, newSetIds);
    term.setIds = Set<int>.from(newSetIds);
    notifyListeners();
  }

  List<Term> getTermsForSets(Set<int> selectedSetIds) {
    if (selectedSetIds.isEmpty) return [];
    return terms
        .where((t) => t.setIds.any((id) => selectedSetIds.contains(id)))
        .toList();
  }

  int getTermCountForSet(int setId) {
    return terms.where((t) => t.setIds.contains(setId)).length;
  }

  int getDueCountForSet(int setId) {
    return terms
        .where((t) => t.setIds.contains(setId) && t.daysUntilNextCheck <= 0)
        .length;
  }

  List<String> getLanguagesForSet(int setId) {
    final langs = <String>{};
    for (final term in terms) {
      if (term.setIds.contains(setId)) {
        langs.add(term.term.language);
        langs.add(term.definition.language);
      }
    }
    final list = langs.toList()..sort();
    return list;
  }

  String getSetName(int setId) {
    for (final s in sets) {
      if (s.id == setId) return s.name;
    }
    return '';
  }
}
