sub pick { $_[0] ? 'T' : () } my @r = (pick(1), pick(0), pick(1)); print scalar(@r), "@r\n";
