package V; use overload 'nomethod' => sub { "nomethod($_[3])" }; sub new { bless {}, shift } package main; my $o = V->new; print $o + 1, " ", $o x 2, "\n";
