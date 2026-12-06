print ref(\*STDOUT), ref(\my $x), ref(\my @a), ref(\my %h), ref(\&CORE::print) || "?", ref(sub {}), ref(\\1), ref(qr/x/), ref(\substr("a", 0, 1)), "\n";
