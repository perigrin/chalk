# ABOUTME: `for my $e (@a, @b) { push @c, sub { $e .= "!" } }`: each closure holds the element, so a call made after
# ABOUTME: the loop stores into @a and @b, as perl does. It held a copy; so did an inner loop over $e.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

sub same ( $name, $src ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n$src\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', $name ) or diag "$r->{why}\nT2: $r->{llvm}{out}$r->{llvm}{err}\nperl: $r->{perl}{out}$r->{perl}{err}";
}

my $p = 'my @a = ("ab"); my @b = ("cd"); my %h = (a => "ab", b => "cd"); my @c; ';
my $run = ' $_->() for @c; print "@a @b $h{a} $h{b}\n";';
same 'two arrays'               => $p . 'for my $e (@a, @b) { push @c, sub { $e .= "!" } }' . $run;
same 'a slice'                  => $p . 'for my $e (@h{qw(a b)}) { push @c, sub { $e .= "!" } }' . $run;
same 'a slice beside an array'  => $p . 'for my $e (@h{qw(a b)}, @a) { push @c, sub { $e .= "!" } }' . $run;
same 'an array through a reference' => $p . 'my $r = \@b; for my $e (@a, @$r) { push @c, sub { $e .= "!" } }' . $run;
same 'an element stored after the loop' => $p . 'for my $e (@h{qw(a b)}) { push @c, sub { $e } } $h{a} = "Z"; print $_->() for @c; print "\n";';
same 'a hash\'s values'         => $p . 'for my $e (values %h) { push @c, sub { $e .= "!" } }' . $run;
same 'one array'                => $p . 'for my $e (@a) { push @c, sub { $e .= "!" } }' . $run;
same 'an inner loop stores it'  => $p . 'for my $e (@a, @b) { for my $f ($e) { $f .= "!" } print "[$e]" }' . $run;
same 'an inner loop, a slice'   => $p . 'for my $e (@h{qw(a b)}) { for my $f ($e) { $f .= "!" } print "[$e]" }' . $run;
same 'two variables'            => 'my ($x, $y) = (1, 2); my @c; for my $e ($x, $y) { push @c, sub { $e .= "!" } } $_->() for @c; print "$x $y\n";';
same( 'a literal item, in a program that stores through a reference into @_', <<'P' );
sub r { my $r = \$_[0]; $$r = 3; return } my @p; for my $t (7, 8) { push @p, sub { print $t } } $_->() for @p; my $v = 1; r($v); print "$v\n";
P
same( '... and stored through one: dies', <<'P' );
sub r { my $r = \$_[0]; $$r = 3; return } my @p; for my $t (7, 8) { push @p, sub { print $t } if $t; print eval { r($t); 1 } // "died"; } $_->() for @p; print "\n";
P
same( '... beside a variable', <<'P' );
sub r { my $r = \$_[0]; $$r = 3; return } my @p; my $v = 5; for my $t (7, $v) { push @p, sub { print $t }; r($t) if $t == 5; } $_->() for @p; print "$v\n";
P
same( '... through a returned reference', <<'P' );
sub r { my $r = \$_[0]; return $r } my @p; for my $t (7, 8) { push @p, sub { $t }; push @p, sub { ${ r($t) } } } print $_->() for @p; print "\n"; my $z = 1; ${ r($z) } = 4; print "$z\n";
P
same( 'a sub that calls a closure for each argument, in a loop over literals', <<'P' );
sub each_arg { my $c = shift; $c->($_) for @_; return } my @a = ('a', 'b'); for my $i (1, 2) { each_arg(sub { $_[0] .= $i }, @a) } print "[@a]\n";
P
done_testing;
