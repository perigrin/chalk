sub g { for my $e ($_[0]) { $e .= 'z'; print "$_[0] " } } my $s = 'ab'; g($s); print "$s\n";
