sub w { ${$_[0]} .= '!' } my %h = (a => 'ab', b => 'cd'); for my $e (@h{qw(a b)}) { w(\$e); print "[$e]"; } print "[$h{a}$h{b}]\n";
