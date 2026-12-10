sub f { return ('ab', 'cd') } my $t = ''; for my $e (f()) { $e =~ s/./X/ if $e =~ /a/; $t .= $e } print "$t\n";
