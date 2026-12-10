use feature 'bitwise'; my %h = (k => 'AB'); my $x; ($x = $h{k}) |.= '  '; print "$x $h{k}\n";
