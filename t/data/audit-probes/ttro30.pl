package V; use overload '""' => sub { "s" }; package W; our @ISA = "V"; sub new { bless {}, shift } package main; print W->new . "", "\n";
