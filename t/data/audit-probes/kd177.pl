my %h; $h{$_}{count}++ for qw(a b a); print "$h{a}{count}$h{b}{count}\n";
