use feature 'try'; no warnings; sub f { for my $i (1..3) { try { return "r$i" if $i == 2 } catch ($e) { } } "end" } print f(), "\n";
