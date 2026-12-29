# ABOUTME: a `my` scalar that lives in memory (handed to a call, referenced, captured) or a field is stored by
# ABOUTME: `$l = <$in>` and by a dereference of undef, and `f( scalar($x) )` hands on $x itself, as perl's do.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub same ( $name, $src ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n$src\n"; close $fh;
    my $r = eval { Chalk::CodeGen::Harness::TapDiff->compare($pl) } // { verdict => 'DIED', why => $@ };
    is( $r->{verdict}, 'SAME', $name ) or diag( ( $r->{why} // '' ) . "\nT2:   " . ( $r->{llvm}{out} // '' ) . "\nperl: " . ( $r->{perl}{out} // '' ) );
}

# f( scalar($x) )
same 'a callee steps the variable under scalar()' => 'sub b { $_[0]++; return } my $x = 1; b(scalar $x); say $x; b(scalar(scalar $x)); say $x; b(scalar($x) + 1); say $x;';
same 'an undef variable or element under scalar() is set' => 'sub b { say defined $_[0] ? 1 : 0; $_[0] = 5; return } my @a; b(scalar($a[2])); say scalar @a; my $u; b(scalar($u)); say $u;';
same 'a method steps its argument under scalar()' => 'package K { sub new { bless {}, shift } sub m { $_[1] .= "!"; return } } my $o = K->new; my $s = "a"; $o->m(scalar($s)); say $s;';
same 'a variable set by a list assignment, under scalar()' => 'sub f { say ref $_[0] } my $x = 1; my ($g) = ($x, $x = []); f(scalar($g)); my @a = (1, 2); $a[-1] = []; my ($p, $q) = @a; f(scalar($q));';
same 'a count under scalar() is a value' => 'sub b { say $_[0]; $_[0] = 9; return } my @z = (7, 8); b(scalar(@z)); say "@z";';

# a dereference of undef
same 'a hash element read makes the hash' => 'sub f { say ref $_[0] } my $x; my $t = $x->{a}; f($x);';
same 'an array element read, a foreach, exists' => 'sub f { say ref $_[0] } my $x; my $t = $x->[0]; f($x); my $y; for my $e (@$y) { } f($y); my $z; my $u = exists $z->{a}{b}; f($z);';
same 'a store through it makes a scalar' => 'sub f { say ref $_[0] } my $x; $$x = 5; f($x); say $$x;';
same 'one that a reference or a closure holds' => 'my $x; my $r = \$x; my $t = $x->{a}; say ref $x, ref $$r; my $y; my $u = $y->[1]; my $c = sub { $y }; say ref $c->();';
same 'a slice, a push' => 'sub f { say ref $_[0] } my $x; my @t = @{$x}{qw(a b)}; f($x); my $y; push @$y, 1; f($y);';

# `$l = <$in>`
my $IN = 'open my $in, "<", \"a\n0" or die;';
same 'a line handed to a sub' => qq{sub f { print "[\$_[0]]" } $IN while (my \$l = <\$in>) { f(\$l) } say "";};
same 'into a variable declared before' => qq{sub f { print "[\$_[0]]" } $IN my \$l; while (\$l = <\$in>) { f(\$l) } say defined \$l ? 1 : 0;};
same 'into one a closure holds' => qq{$IN my \$l; my \$s = sub { print "[\$l]" }; while (\$l = <\$in>) { \$s->() } say "";};
same 'closures of each pass' => qq{$IN my \@s; while (my \$l = <\$in>) { push \@s, sub { print "[\$l]" } } \$_->() for \@s; say "";};
same 'into a field' => qq{use feature "class"; no warnings; class R { field \$l :reader; method r (\$in) { \$l = <\$in>; my \$a = \$l; \$l = <\$in>; return "\$a|\$l" } } $IN my \$r = R->new; say \$r->r(\$in), \$r->l;};
done_testing;
