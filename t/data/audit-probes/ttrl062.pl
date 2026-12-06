my @m = ("a1b2" =~ /(\d)/g); print "@m ", defined $1 ? $1 : "u", "\n";
