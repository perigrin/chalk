sub run { my $o = shift; $o->m for 1, 2 } package K; sub m { print "[$_]" } package main; run(bless {}, 'K'); print "\n";
