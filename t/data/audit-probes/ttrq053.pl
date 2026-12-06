use feature 'state'; sub mk { sub { state $n = 0; ++$n } } my $a = mk(); my $b = mk(); print $a->(), $a->(), $b->(), "\n";
