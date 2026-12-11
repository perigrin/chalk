open my $fh, '>', \my $buf; my @a = ('ab', 'cd'); for my $e (@a) { printf $fh "<%s>", $e; $e .= '!' } close $fh; print "[$buf][@a]\n";
