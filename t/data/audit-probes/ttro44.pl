package V; use overload '-' => sub { join ",", map { defined $_ ? (ref $_ ? "o" : $_) : "u" } @_ }; sub new { bless {}, shift } package main; my $o = V->new; print $o - 1, " ", 1 - $o, "\n";
