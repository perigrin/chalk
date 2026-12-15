# ABOUTME: At CHECK time, one line to STDERR per call a test file makes of a Test::Chalk export:
# ABOUTME: TC <tab> FUNC <tab> each argument's kind <tab> file:line. Read by tools/test-chalk-call-census.pl.
package Chalk::CodeGen::Harness::TestChalkCensus;
# Walks main's code and every sub or anon sub reachable from it.
use v5.42.0;
use B qw(class svref_2object);

my %seen_cv;
my $cur_line = '?';

sub _cv_of_gv ($cv, $op) {
    my $gv = class($op) eq 'PADOP' ? (($cv->PADLIST->ARRAYelt(1)->ARRAY)[$op->padix]) : $op->gv;
    return $gv;
}

sub shape ($cv, $o) {
    $o = $o->first while $o->name eq 'null' && class($o) ne 'OP' && $o->flags & B::OPf_KIDS && !${$o->first->sibling} ;
    my $n = $o->name;
    # (an ex-padsv under a padrange: its pad slot is the padrange's, not its targ)
    if ( $n eq "null" && $o->targ ) { my $was = substr( B::ppname( $o->targ ), 3 ); return "my-" . { padsv => "scalar", padav => "array", padhv => "hash" }->{$was} if $was =~ /^pad[sah]v$/; $n = $was }
    return 'const'  if $n eq 'const';
    if ($n =~ /^pad[sah]v$/) {
        my $pn = ($cv->PADLIST->ARRAYelt(0)->ARRAY)[$o->targ];
        my $outer = $pn && $pn->can('FLAGS') && ($pn->FLAGS & B::PADNAMEf_OUTER()) ? 1 : 0;   # PADNAMEf_OUTER
        return ($outer ? 'captured-' : 'my-') . ($n eq 'padsv' ? 'scalar' : $n eq 'padav' ? 'array' : 'hash');
    }
    return 'our-scalar' if $n eq 'gvsv' || $n eq 'rv2sv';
    return 'element'    if $n =~ /^(?:helem|aelem|aelemfast(?:_lex)?|multideref)$/;
    return 'call'       if $n eq 'entersub';
    return 'anon-sub'   if $n eq 'anoncode';
    return 'ref-of'     if $n eq 'srefgen' || $n eq 'refgen';
    return 'anon-ref'   if $n =~ /^anon(?:list|hash)$/;
    return 'match'      if $n =~ /^(?:match|qr|subst)$/;
    return 'string-expr' if $n =~ /^(?:concat|multiconcat|stringify|sprintf|join)$/;
    return 'compare'    if $n =~ /^(?:[ins]_?(?:eq|ne|lt|gt|le|ge)|eq|ne|lt|gt|le|ge|seq|sne|slt|sgt|sle|sge|not|defined|exists|isa|ncmp|scmp)$/;
    return 'list-expr'  if $n =~ /^(?:list|pushmark|sort|grep|map|keys|values|split)$/;
    return "op:$n";
}

sub walk ($cv, $o) {
    return unless $o && $$o;
    $cur_line = $o->file . ':' . $o->line if $o->name =~ /^(?:next|db)state$/;
    if ($o->name eq 'entersub') {
        my @kids; my $k = $o->first; $k = $k->first if $k->name eq 'null' && $k->flags & B::OPf_KIDS;
        for (my $c = $k; $c && $$c; $c = $c->sibling) { push @kids, $c }
        shift @kids if @kids && $kids[0]->name =~ /\A(?:pushmark|padrange)\z/;
        my $last = pop @kids;   # the cv
        my $l = $last; $l = $l->first while $l && $$l && $l->name eq 'null' && $l->flags & B::OPf_KIDS;
        if ($l && $$l && $l->name eq 'gv') {
            my $gv = _cv_of_gv($cv, $l);
            goto KIDS unless $gv && $gv->isa("B::GV");
            my $code = $gv->CV;
            if ($$code && $code->GV->STASH->NAME eq 'Test::Chalk') {
                print STDERR join("\t", 'TC', $gv->NAME, join(',', map { shape($cv, $_) } @kids) || '-', $cur_line), "\n";
            }
        }
    }
    KIDS:
    if ($o->name eq 'anoncode') {
        my $sv = (($cv->PADLIST->ARRAYelt(1)->ARRAY)[$o->targ]);
        walk_cv($sv) if $sv && $sv->isa('B::CV');
    }
    if ($o->flags & B::OPf_KIDS) { for (my $c = $o->first; $c && $$c; $c = $c->sibling) { walk($cv, $c) } }
}

sub walk_cv ($cv) {
    return if $seen_cv{$$cv}++ || !${$cv->ROOT};
    walk($cv, $cv->ROOT);
}

CHECK {
    walk(B::main_cv, B::main_root);
    # named subs of main and other test-file packages (not modules' own)
    no strict 'refs';
    for my $pkg ('main') {
        for my $n (keys %{"${pkg}::"}) {
            my $code = *{"${pkg}::$n"}{CODE} or next;
            my $c = svref_2object($code);
            next unless $c->FILE eq $0;
            walk_cv($c);
        }
    }
}
1;
