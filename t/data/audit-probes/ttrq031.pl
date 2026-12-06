sub mypush(\@@) { my $a = shift; push @$a, @_; scalar @$a } my @a; mypush @a, 1, 2; print mypush(@a, 3), "@a\n";
