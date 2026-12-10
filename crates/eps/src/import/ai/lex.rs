// Modified from upstream by Bluetwinklez (renamed for Lantern); see NOTICE.
//! The scanner of the editing data: PostScript-like tokens, read line by line.
//!
//! Backed by `lantern_eps::ai_lex`.

pub(super) use lantern_eps::ai_lex::{Lexer, Tok, Token, number};
