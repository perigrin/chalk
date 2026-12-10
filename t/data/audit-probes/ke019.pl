sub g { for my $e ($_[0]) { $_[0] .= 'y'; print "$e " } } my $s = 'ab'; g($s); print "$s\n";
