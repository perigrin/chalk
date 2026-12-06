package V; use overload '""' => "str"; sub str { "S" } sub new { bless {}, shift } package main; print V->new . "", "\n";
