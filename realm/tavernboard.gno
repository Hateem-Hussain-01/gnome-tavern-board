// Package tavernboard is the Gnome Tavern Board: an on-chain notice board
// for the Gnome Tavern Hackathon (DoraHacks, Gno.land testnet).
//
// Anyone can pin a note to the tavern wall — a quest, a shout, an offer of
// help, or a request for help — and anyone except the author can like a
// note once. Authors can take their own notes down. The board renders as
// Markdown in gnoweb, newest first, and can be filtered by category
// (Render("quest"), Render("shout"), Render("offer"), Render("help")).
//
// No funds are held or moved by this realm: there is nothing here that can
// lose anyone's money. Posting and liking only cost gas.
package tavernboard

import (
	"strconv"
	"strings"

	"gno.land/p/nt/markdown/sanitize/v0"
)

// Categories a note can belong to.
const (
	CategoryQuest = "quest"
	CategoryShout = "shout"
	CategoryOffer = "offer"
	CategoryHelp  = "help"
)

// MaxNoteLen is the longest note text allowed (280 characters, like a shout).
const MaxNoteLen = 280

// MaxNotes caps the board so state cannot grow without bound.
const MaxNotes = 200

// Note is one pinned note on the tavern board.
type Note struct {
	ID       int
	Author   address
	Text     string
	Category string
	Likes    int
	LikedBy  []address
}

var (
	notes  []Note
	nextID int = 1
)

// isCategory reports whether c is one of the four allowed categories.
func isCategory(c string) bool {
	return c == CategoryQuest || c == CategoryShout || c == CategoryOffer || c == CategoryHelp
}

// cleanText strips newlines (one note must stay one line on the board) and
// trims surrounding spaces.
func cleanText(text string) string {
	text = strings.ReplaceAll(text, "\n", " ")
	text = strings.ReplaceAll(text, "\r", " ")
	return strings.TrimSpace(text)
}

// PostNote pins a new note to the board and returns its ID.
// It panics on empty text, text longer than MaxNoteLen, an unknown
// category, or a full board.
func PostNote(cur realm, text string, category string) int {
	text = cleanText(text)
	if text == "" {
		panic("tavernboard: note text must not be empty")
	}
	if len(text) > MaxNoteLen {
		panic("tavernboard: note text must be at most 280 characters")
	}
	if !isCategory(category) {
		panic("tavernboard: category must be quest, shout, offer or help")
	}
	if len(notes) >= MaxNotes {
		panic("tavernboard: the board is full")
	}
	note := Note{
		ID:       nextID,
		Author:   cur.Previous().Address(),
		Text:     text,
		Category: category,
		Likes:    0,
		LikedBy:  []address{},
	}
	nextID++
	notes = append(notes, note)
	return note.ID
}

// findNote returns the index of the note with the given ID, or -1.
func findNote(id int) int {
	for i, n := range notes {
		if n.ID == id {
			return i
		}
	}
	return -1
}

// LikeNote likes a note. Each address can like a given note once, and
// authors cannot like their own notes. It panics on an unknown note,
// a repeat like, or a self-like.
func LikeNote(cur realm, id int) {
	i := findNote(id)
	if i < 0 {
		panic("tavernboard: no note with that id")
	}
	caller := cur.Previous().Address()
	if notes[i].Author == caller {
		panic("tavernboard: you cannot like your own note")
	}
	for _, a := range notes[i].LikedBy {
		if a == caller {
			panic("tavernboard: you already liked this note")
		}
	}
	notes[i].LikedBy = append(notes[i].LikedBy, caller)
	notes[i].Likes++
}

// DeleteNote removes a note. Only its author can delete it.
// It panics on an unknown note or when the caller is not the author.
func DeleteNote(cur realm, id int) {
	i := findNote(id)
	if i < 0 {
		panic("tavernboard: no note with that id")
	}
	if notes[i].Author != cur.Previous().Address() {
		panic("tavernboard: only the author can delete this note")
	}
	notes = append(notes[:i], notes[i+1:]...)
}

// GetNote returns the note with the given ID. It panics on an unknown ID.
func GetNote(id int) Note {
	i := findNote(id)
	if i < 0 {
		panic("tavernboard: no note with that id")
	}
	return notes[i]
}

// ListNotes returns all notes, oldest first.
func ListNotes() []Note {
	return notes
}

// NoteCount returns how many notes are on the board.
func NoteCount() int {
	return len(notes)
}

// TotalLikes returns the sum of likes across all notes.
func TotalLikes() int {
	total := 0
	for _, n := range notes {
		total += n.Likes
	}
	return total
}

// Render returns the board as Markdown for gnoweb. With an empty path it
// shows every note, newest first; with a category name as the path
// ("quest", "shout", "offer", "help") it shows only that category.
func Render(path string) string {
	filter := strings.Trim(path, "/")
	if filter != "" && !isCategory(filter) {
		filter = ""
	}
	var b strings.Builder
	b.WriteString("# 🍺 Gnome Tavern Board\n\n")
	b.WriteString("The notice board of the Gnome Tavern. Pin a quest, a shout, ")
	b.WriteString("an offer of help, or a request for help — and like the notes ")
	b.WriteString("the tavern values. Built for the Gnome Tavern Hackathon on Gno.land.\n\n")
	b.WriteString("**" + strconv.Itoa(len(notes)) + " notes · " +
		strconv.Itoa(TotalLikes()) + " likes**\n\n")
	b.WriteString("Filter: [all](.) · [quests](quest) · [shouts](shout) · " +
		"[offers](offer) · [help wanted](help)\n\n")
	shown := 0
	for i := len(notes) - 1; i >= 0; i-- {
		n := notes[i]
		if filter != "" && n.Category != filter {
			continue
		}
		shown++
		b.WriteString("## #" + strconv.Itoa(n.ID) + " — " + n.Category + "\n\n")
		// Note text is user-supplied: sanitize it once, here, so it cannot
		// inject headings, links or other Markdown structure into the board.
		b.WriteString(sanitize.InlineText(n.Text) + "\n\n")
		b.WriteString("_by `" + n.Author.String() + "` · " +
			strconv.Itoa(n.Likes) + " likes_\n\n")
		b.WriteString("---\n\n")
	}
	if shown == 0 {
		if filter != "" {
			b.WriteString("_No " + filter + " notes yet. Be the first to pin one!_\n")
		} else {
			b.WriteString("_The board is empty. Be the first to pin a note!_\n")
		}
	}
	return b.String()
}
