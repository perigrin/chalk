sub f { return ('ab', 'cd') } my $t = ''; for my $e (f()) { $t .= sprintf('%s,', $e) } print "[$t]\n";
