my %h = (a => 'xy', b => 'xz'); for (values %h) { s/x/X/ } print "$h{a}$h{b}\n";
