my %h = (a => 'ab', b => 'cd'); my @r = grep { print defined(builtin::blessed($_)) ? 1 : 0, defined(builtin::reftype($_)) ? 1 : 0; $_ .= '!'; 1 } @h{qw(a b)}; print "[@r][$h{a}$h{b}]\n";
