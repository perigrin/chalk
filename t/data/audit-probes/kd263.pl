my $r = ['a', 'b']; $_ .= 'z' for @$r; my %h = (l => ['c']); $_ .= 'y' for @{ $h{l} }; print "@$r @{$h{l}}\n";
