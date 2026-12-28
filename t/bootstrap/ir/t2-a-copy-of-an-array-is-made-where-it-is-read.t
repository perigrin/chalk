# ABOUTME: `my @q = @p` copies @p as it is then, not as a later write through a reference leaves it;
# ABOUTME: a merge of an array's versions is written through a reference, and a package array or hash is refilled from a list.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

while ( my $src = <DATA> ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.t');
    print $fh "use v5.42; use experimental 'class'; $src"; close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $src =~ s/\n//r or diag( $r->{why} // '' );
}
done_testing;
__DATA__
sub f ($m) { my @p = map { $_ + 1 } 0 .. $m; my $r = \@p; push @$r, "s"; my @q = @p; $r->[0] = "z"; return [ $r, \@q ] } print join("|", map { "@$_" } f(2)->@*), "\n";
sub f ($m) { my @p; @p = map { $_ + 1 } 0 .. $m if $m; my $r = \@p; push @$r, "s"; my @q = @p; $r->[0] = "z"; return [ $r, \@q ] } print join("|", map { "@$_" } f(2)->@*), "\n";
sub f ($m) { my @p; @p = map { $_ + 1 } 0 .. $m if $m; my $r = \@p; push @$r, "s"; my $q = "@p"; $r->[0] = "z"; return [ $r, [$q] ] } print join("|", map { "@$_" } f(2)->@*), "\n";
sub f ($m) { my @p; @p = map { $_ + 1 } 0 .. $m if $m; my $r = \$p[0]; push @p, "s"; my @q = @p; $$r = "z"; my $n = "@p"; $$r = "y"; return [ \@p, \@q, [$n] ] } print join("|", map { "@$_" } f(2)->@*), "\n";
sub f ($m, $r) { my @q = $r->@*; $r->[0] = "z"; my @s = $r->@*; $r->[0] = "k"; return [ $r, \@q, \@s ] } print join("|", map { "@$_" } f(2, [5, 6])->@*), "\n";
my @p = (1, 2); my $r = \@p; my @q = @p; $r->[0] = "z"; print "@p|@q\n";
sub f { my @p = (1, 2); my $r = \@p; my @q = @p; $r->[0] = "z"; return [ $r, \@q ] } print join("|", map { "@$_" } f()->@*), "\n";
sub f { my @p = (1, 2); my %h = (a => 1); my $r = \@p; my $s = \%h; my @q = (0, @p, 5); my %g = %h; my @m = (@p, %h); $r->[0] = "z"; $s->{a} = 7; return [ $r, \@q, [%g], \@m ] } print join("|", map { "@$_" } f()->@*), "\n";
sub f ($r) { my @o; for my $i (1 .. 3) { my @q = $r->@*; $r->[0] .= $i; push @o, \@q } return \@o } print join("|", map { "@$_" } f([ 1, 2 ])->@*), "\n";
sub f ($r) { my @q = ($r->@*, push($r->@*, 3), $r->@*); $r->[0] = 9; return \@q } print "@{f([1, 2])}\n";
sub f ($max, $sl) { my @p; @p = map { $_ + 1 } 0 .. $max if defined $max; my $r = \@p; push @$r, "s" if $sl; push @p, "t"; my $n = @p; $r->[0] = "z"; return "$n@p" } print f(2, 1), "|", f(undef, 1), "|", f(1, 0), "\n";
sub f ($max, $sl) { my @p; @p = map { $_ + 1 } 0 .. $max if defined $max; my $r = \@p; push @$r, "s"; my @q = @p; $r->[0] = "z"; shift @p if $sl; return [ $r, \@p, \@q ] } for my $x (f(2, 1), f(undef, 1), f(1, 0)) { print join("|", map { "@$_" } @$x), $x->[0] == $x->[1] ? "same" : "not", "\n" }
our @A = (3, 1, 2); sub f ($c) { @A = grep { $_ > $c } @A; return } my $r = \@A; f(1); print "@A|@$r\n"; f(5); print scalar(@A), scalar(@$r), "\n";
our %H; sub f ($r) { %H = ($r->%*, q => 1); $H{z} = 1; return } my $h = { a => 1, b => 2 }; f($h); print join(",", map { "$_$H{$_}" } sort keys %H), scalar(keys %$h), "\n";
our (%H, @P); sub f ($r) { %H = $r->%*; return } my $h = { a => 1, b => 2 }; f($h); $H{z} = 1; print join(",", map { "$_$H{$_}" } sort keys %H), scalar(keys %$h), "\n"; sub k (@l) { @P = (); @P = map { [ $_, 1 ] } @l; push @P, [ 0, 0 ]; return } k(4, 5); k(1, 2, 3); print join("|", map { "@$_" } @P), "\n";
sub f ($c, $r) { my @in = $r->@*; @in = () if $c == 1; @in = grep { $_ } @in if $c == 2; for my $x (@in) { $x .= "!" } my $o = "@in"; for my $x (@in) { g($x); $x = 1 if $x eq "a!" } return $o . "@in" . @in } sub g ($x) { 1 } print f(1, ["a", 0]), f(2, ["a", 0]), f(3, ["a", 0]), "\n";
sub g ($r) { $r->[0]++; return $r->[0] } sub f { my @p = (1, 2); my @s = (5); my $r = \@p; my @q = (@p, g($r), @s, @p); $r->[0] = "z"; return [ \@p, \@q ] } print join("|", map { "@$_" } f()->@*), "\n";
sub f ($c) { my @p = (1, 2); my @s = (5); my $r = \@p; my @q = (@p, ($c ? push(@s, 1) : 0), @s, ($c ? @p : ())); $r->[0] = "z"; push @s, 8; return [ \@p, \@q ] } print join("|", map { "@$_" } f(1)->@*, f(0)->@*), "\n";
sub f ($n) { my @o = grep { defined } $n->[0]->@*, ($n->[1] ? $n->[1] : ()), ($n->[2] // [])->@*; return @o } print join(",", f([ [ 1, 2 ], 3 ]), f([ [], 0, [ 4 ] ])), "\n";
my $o = [1]; my @l = (@$o, push(@$o, 9)); print "@l\n";
our $x = 1; sub c { $x = 3; 2 } my @l = (@{[ $x ]}, c()); print "@l\n";
my $o = [1]; my @l = (@$o, push(@$o, 9) + 1); print "@l\n";
my $o = [1, 2]; my @l = (@$o, shift(@$o)); print "@l|@$o\n";
my $o = [1]; my $p = [5]; my @l = (@$o, push(@$o, 9), @$p); push @$p, 6; print "@l\n";
my $o = [1]; my %h = (a => scalar(@$o), b => push(@$o, 9)); my @m = (@$o, push(@$o, 3), @$o); print "$h{a}$h{b} @m\n";
my $o = [1, 2]; my @l = (@$o, do { $o->[0] = 7; 3 }); print "@l\n";
my $o = [1]; for my $i (1, 2) { my @l = (@$o, push(@$o, $i)); print "@l\n" }
my $o = [1]; my $r = [@$o, push(@$o, 9)]; print "@$r\n";
