package V; use overload '+' => \&add; sub add { "V::add" } sub new { bless {}, shift } package main; print V->new + 1, "\n";
