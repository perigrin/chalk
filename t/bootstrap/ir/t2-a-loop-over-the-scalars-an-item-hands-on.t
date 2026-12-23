# ABOUTME: a foreach, map or grep over a choice of lists, over a grep whose map's body calls unknown code, and over
# ABOUTME: `X // ()` walks the scalars perl hands on: a store through the loop's variable is seen where they live.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# B::SoN once refused each: subs of chalk's own (Concat::const_pattern,
# Regex::Graph::_any_ascii, the builder's _choices) loop over them.
sub same ( $src, $name ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // '', "\n", $r->{llvm}{out} // '', "want\n", $r->{perl}{out} // '';
}

same( <<'EOP', q{a map over ?: of a slice and an array} );
use v5.42; sub mk { my ($k, @i) = @_; return bless { k => $k, i => [@i] }, 'N' } package N { sub leaves { my ($s) = @_; return $s unless $s->{i}->@*; return map { $_->leaves } $s->{k} eq 't' ? $s->{i}->@[1, 2] : $s->{i}->@*; } } print join(",", map { $_->{k} } main::mk('t', map { main::mk($_) } 1 .. 3)->leaves), "|", join(",", map { $_->{k} } main::mk('u', map { main::mk($_) } 1 .. 3)->leaves), "\n";
EOP

same( <<'EOP', q{stored through it} );
use v5.42; my @a = (1 .. 4); my $k = 1; my $bump = sub { $_[0] .= "!" }; my @r = map { $bump->($_); $_ } $k ? @a[1, 2] : @a; print "@r|@a\n"; $k = 0; @r = map { $bump->($_); $_ } $k ? @a[1, 2] : @a; print "@r|@a\n";
EOP

same( <<'EOP', q{a grep over X // ()} );
use v5.42; sub anyb { my ($n, $b) = @_; return 1 if $n->{hit}; return scalar grep { anyb($_, $b) } ( +($n->{items} // [])->@*, +($n->{alts} // [])->@*, $n->{body} // () ); } print anyb({ items => [ { hit => 1 }, { hit => 0 } ], body => { hit => 1 } }, 0), anyb({ alts => [ { hit => 0 } ] }, 0), "\n";
EOP

same( <<'EOP', q{stored through X // ()} );
use v5.42; my $n = { items => [ 1, 2 ], body => 3 }; my $f = sub { $_[0] .= "y"; 1 }; my $c = grep { $f->($_) } ( +($n->{items} // [])->@*, +($n->{alts} // [])->@*, $n->{body} // () ); print "$c|$n->{items}->@*|$n->{body}|", (exists $n->{alts} ? 1 : 0), "\n";
EOP

same( <<'EOP', q{a map calling unknown code over a grep} );
use v5.42; package P { sub in { $_[0]{in} } sub pat { my ($s) = @_; $s->{n}++; return $s->{v} } } my $s = bless { in => [ (map { bless { v => $_, n => 0 }, 'P' } 1 .. 2), undef ] }, 'P'; my @p = map { $_->pat } grep { ref } $s->in->@*; print "@p|", join(",", map { $_->{n} } grep { ref } $s->in->@*), "\n";
EOP

same( <<'EOP', q{stored through that grep} );
use v5.42; package P { sub in { $_[0]{in} } } my $s = bless { in => [ 1, 0, 2 ] }, 'P'; my $f = sub { $_[0] .= "!"; $_[0] }; my @p = map { $f->($_) } grep { $_ } $s->in->@*; print "@p|@{ $s->in }\n";
EOP

same( <<'EOP', q{a foreach storing through X // (), which makes no entry} );
use v5.42; my $n = { body => 3 }; my $f = sub { $_[0] .= "y"; 1 }; for my $e (1, $n->{body} // ()) { my $x = $e; $f->($e) if $e > 1; print "$x$e," } print "$n->{body}\n"; for my $e (1, $n->{nope} // ()) { $f->(my $y = 1); print "[$e]" } print exists $n->{nope} ? "made" : "no", "\n";
EOP

done_testing;
