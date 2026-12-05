# ABOUTME: `my @c = @_` is a copy: a later list assignment, undef or store into @_ leaves @c as it was.
# ABOUTME: Perl's answer (a shape refused for another reason: that refusal). B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Eighth final audit, R28: `sub f { my @c = @_; @_ = (9); "@c|@_" }` printed
# `9|9` for perl's `1 2|9`. The wire binds @c to @_, and the refusal for a
# sub that changes @_ after the copy knew shift, pop, splice, push, unshift.
sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{sub f { my @c = @_; @_ = (9); "@c|@_" } print f(1, 2), "\n";},                                  # trs386
    q{sub f { my @c = @_; @_ = (); scalar(@c) . scalar(@_) } print f(1, 2), "\n";},                   # trs385
    q{sub f { my @c = @_; $_[0] = 7; "@c" } my @a = (1, 2); print f(@a), "\n";},
    q{sub f { my @c = @_; $#_ = 0; "@c" } print f(1, 2), "\n";},
    q{sub f { my ($x, @c) = @_; @_ = (9); "$x @c|@_" } print f(1, 2), "\n";},
    q{sub f { my ($x, $y) = @_; @_ = (9); "$x $y|@_" } print f(1, 2), "\n";},
    q{sub f { my %c = @_; @_ = (9); join(",", %c) . "|@_" } print f(1, 2), "\n";},
    q{sub f { my @c = @_; "@c|@_" } print f(1, 2), "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}
# (shapes refused for another reason: perl's answer or that refusal)
for my $src (
    q{sub f { my @c = @_; undef @_; scalar(@c) . scalar(@_) } print f(1, 2), "\n";},
    q{sub f { my @c = @_; (@_, my $y) = (5); "@c" } print f(1, 2), "\n";},
    q{sub f { my @c = @_; shift; "@c|@_" } print f(1, 2, 3), "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    ok( $v eq 'SAME' || $v eq 'REFUSED' && $why =~ /\S/, "perl's answer or a refusal by name: $src" ) or diag "$v $why";
}

done_testing;
