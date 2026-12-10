my %h = (a => 'p', b => 'q'); my @v = @h{qw(a b)}; my %c; @c{qw(x y)} = @h{qw(a b)}; $c{x} .= 'z'; $v[1] .= 'y'; print "$c{x} $v[1] $h{a} $h{b}\n";
