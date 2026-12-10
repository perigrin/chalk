sub f { return ('ab', 'cd') } my $s = ''; for my $e (f()) { $e =~ s/./X/; $s .= $e; next } print "$s\n";
