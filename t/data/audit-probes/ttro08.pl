package V; use overload 'bool' => sub { $_[0]{v} > 0 }; sub new { bless {v => $_[1]}, $_[0] } package main; print V->new(1) ? "t" : "f", V->new(0) ? "t" : "f", !V->new(0) ? "t" : "f", "\n";
