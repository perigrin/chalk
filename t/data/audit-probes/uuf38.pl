use feature 'try'; no warnings; sub f { for my $i (1..3) { try { die "d\n" if $i == 2 } catch ($e) { return "c$i" } } "end" } print f(), "\n";
