package V; use overload '+' => "add"; sub add { "V::add" } sub new { bless {}, shift } package W; our @ISA = "V"; sub add { "W::add" } package main; print W->new + 1, "\n";
