package tavernboard

import "testing"

// NOTE: gno test runs all tests in this package against ONE shared realm
// state, in alphabetical order. Tests below therefore never assume absolute
// note IDs or counts — they measure deltas and use the IDs functions return.

// TestPostNoteAndList pins two notes and checks they are stored, listed
// and counted.
func TestPostNoteAndList(cur realm, t *testing.T) {
	before := NoteCount()
	id1 := PostNote(cross(cur), "Brave souls wanted for the dragon's cave.", "quest")
	id2 := PostNote(cross(cur), "Free ale for anyone who fixes the roof!", "offer")
	if id2 != id1+1 {
		t.Fatalf("expected consecutive note ids, got %d and %d", id1, id2)
	}
	if NoteCount() != before+2 {
		t.Fatalf("expected %d notes, got %d", before+2, NoteCount())
	}
	all := ListNotes()
	found1, found2 := false, false
	for _, n := range all {
		if n.ID == id1 && n.Text == "Brave souls wanted for the dragon's cave." && n.Category == "quest" {
			found1 = true
		}
		if n.ID == id2 && n.Category == "offer" {
			found2 = true
		}
	}
	if !found1 || !found2 {
		t.Fatalf("ListNotes did not return both new notes: %+v", all)
	}
	if GetNote(id1).Author.String() == "" {
		t.Fatalf("expected the note author to be set")
	}
}

// TestGetNote checks a single note can be read back by ID.
func TestGetNote(cur realm, t *testing.T) {
	id := PostNote(cross(cur), "Lost: one gnome, answers to Pip.", "help")
	n := GetNote(id)
	if n.Text != "Lost: one gnome, answers to Pip." || n.Category != "help" {
		t.Fatalf("GetNote returned unexpected note: %+v", n)
	}
	if n.Likes != 0 {
		t.Fatalf("expected a new note to have 0 likes, got %d", n.Likes)
	}
}

// TestPostNoteCleansText checks newlines are stripped and spaces trimmed.
func TestPostNoteCleansText(cur realm, t *testing.T) {
	id := PostNote(cross(cur), "  First line\nSecond line\r\n", "shout")
	n := GetNote(id)
	if n.Text != "First line Second line" {
		t.Fatalf("expected cleaned text, got %q", n.Text)
	}
}

// TestDeleteNote checks the author can remove their own note.
func TestDeleteNote(cur realm, t *testing.T) {
	before := NoteCount()
	id := PostNote(cross(cur), "This note will be taken down.", "shout")
	if NoteCount() != before+1 {
		t.Fatalf("expected %d notes before delete, got %d", before+1, NoteCount())
	}
	DeleteNote(cross(cur), id)
	if NoteCount() != before {
		t.Fatalf("expected %d notes after delete, got %d", before, NoteCount())
	}
}

// TestRender checks the board Markdown contains the notes, newest first,
// and that a category filter hides other categories. (Render sanitizes
// note text, so checks use substrings without punctuation.)
func TestRender(cur realm, t *testing.T) {
	PostNote(cross(cur), "Quest: find the golden mushroom", "quest")
	PostNote(cross(cur), "Shout: the tavern is open", "shout")
	all := Render("")
	if !contains(all, "golden mushroom") || !contains(all, "tavern is open") {
		t.Fatalf("Render(\"\") missing notes:\n%s", all)
	}
	quests := Render("quest")
	if !contains(quests, "golden mushroom") || contains(quests, "tavern is open") {
		t.Fatalf("Render(\"quest\") did not filter correctly:\n%s", quests)
	}
	// Newest first: the shout must appear before the quest in the full board.
	if indexOf(all, "tavern is open") > indexOf(all, "golden mushroom") {
		t.Fatalf("Render(\"\") is not newest first:\n%s", all)
	}
}

// contains reports whether s contains sub.
func contains(s, sub string) bool {
	if sub == "" {
		return true
	}
	for i := 0; i+len(sub) <= len(s); i++ {
		if s[i:i+len(sub)] == sub {
			return true
		}
	}
	return false
}

// indexOf returns the first index of sub in s, or -1.
func indexOf(s, sub string) int {
	for i := 0; i+len(sub) <= len(s); i++ {
		if s[i:i+len(sub)] == sub {
			return i
		}
	}
	return -1
}
