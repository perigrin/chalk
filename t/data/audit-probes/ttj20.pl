my @r = ({n => "x", a => 30}, {n => "y", a => 25}, {n => "z", a => 30}); my @s = sort { $b->{a} <=> $a->{a} || $a->{n} cmp $b->{n} } @r; my @names = map { "$_->{n}$_->{a}" } @s; print "@names\n";
