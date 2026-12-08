my %h; $h{a}{b}[2] = 1; print scalar(@{ $h{a}{b} }), defined($h{a}{b}[0]) ? 'd' : 'u', "\n";
