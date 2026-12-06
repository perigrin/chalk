package V; use overload 'x' => sub { V->new($_[0]{v} x $_[1]) }, '""' => sub { $_[0]{v} }; sub new { bless {v => $_[1]}, $_[0] } package main; print V->new("ab") x 2, "\n";
