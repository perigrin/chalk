package V; use overload '@{}' => sub { $_[0]->() }; sub new { my @d = (1, 2, 3); bless sub { \@d }, shift } package main; my $o = V->new; print "@$o $$o[0] ", scalar(@$o), "\n";
