my $r = ['ab', 'cd']; for my $e (@$r) { $e =~ tr/a-z/A-Z/; print "@$r " } print "@$r\n";
