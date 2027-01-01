; chalk runtime: Chalk::Impl::ENV
@si_Chalk_Impl_ENV_1 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::ENV::FETCH\00"
@si_Chalk_Impl_ENV_2 = private unnamed_addr constant [17 x i8] c"Chalk::Impl::ENV\00"
@si_Chalk_Impl_ENV_3 = private unnamed_addr constant [6 x i8] c"FETCH\00"
@si_Chalk_Impl_ENV_4 = private unnamed_addr constant [61 x i8] c"Unrecognized parameters for \22Chalk::Impl::ENV\22 constructor: \00"
@si_Chalk_Impl_ENV_4.box = private constant %Str { i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_ENV_4, i64 0, i64 0), i64 60, i8 0 }
@si_Chalk_Impl_ENV_5 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_ENV_5.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_ENV_5, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_ENV_6 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_ENV_6.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_ENV_6, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_ENV_7 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_ENV_7.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_ENV_7, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_ENV_8 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_ENV_8.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_ENV_8, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_ENV_9 = private unnamed_addr constant [35 x i8] c" at Chalk::Impl::ENV::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_ENV_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $key
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_cell_set(%Slot* %v0, %Slot %a1)
  %v4 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v4)
  %v6.s0 = call %Str @t2_slot_str(%Slot %v4)
  %v6.a0 = call i8* @t2_cstr(%Str %v6.s0)
  %v6.r = call i8* @getenv(i8* %v6.a0)
  %v6 = call %Slot @t2_box_cstr(i8* %v6.r)
  call void @t2_free(i8* %v6.a0)
  call void @t2_drop_read(%Str %v6.s0, %Slot %v4)
  call void @t2_drop(%Slot %v4)
  %v8 = load i1, i1* @t2_dying
  br i1 %v8, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v6)
  %v10 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v10)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v10
cont2:
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v6
}

define internal %Slot @fi_Chalk_Impl_ENV_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_ENV_1, i64 0, i64 0), i64 23)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_ENV_2, i64 0, i64 0), i64 16)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_ENV_3, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_ENV_FETCH(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_ENV___INITFIELDS() {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v2, %Array* %v3)
  call void @t2_drop_array(%Array* %v3)
  %v6 = call %Slot @t2_aref(%Array* %v2)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  %v8 = select i1 %v0, %Slot %v6, %Slot %v7
  call void @t2_dup(%Slot %v8)
  call void @t2_drop_array(%Array* %v2)
  ret %Slot %v8
}

define internal %Slot @fi_Chalk_Impl_ENV___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_ENV___INITFIELDS()
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_ENV_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_ENV_2, i64 0, i64 0), i64 16)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  call void @t2_drop(%Slot %v27)
  %v31 = add i64 0, 2
  %v32 = call %Slot @t2_aget(%Array* %v23, i64 %v31)
  call void @t2_dup(%Slot %v32)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v32)
  call void @t2_drop(%Slot %v32)
  %v37 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v37)
  call void @t2_drop(%Slot %v37)
  %v40 = add i1 0, 0
  %v41 = add i1 0, 1
  store i1 %v40, i1* @t2_want
  store i1 %v41, i1* @t2_void
  %v43 = call %Slot @fi_Chalk_Impl_ENV___INITFIELDS()
  call void @t2_drop(%Slot %v43)
  %v45 = load i1, i1* @t2_dying
  br i1 %v45, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v47 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v47)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v47
cont2:
  %v52 = call i64 @t2_hcount(%Slot %v11)
  %v53 = call i1 @t2_truth_i64(i64 %v52)
  br i1 %v53, label %then3, label %else5
then3:
  %v54 = call %Str @t2_str(i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_ENV_4, i64 0, i64 0), i64 60)
  %v55 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v57 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_ENV_5, i64 0, i64 0), i64 2)
  %v58 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_ENV_5.box to i64))
  %v59 = call %Slot @t2_join_s(%Slot %v58, %Array* %v55)
  call void @t2_drop_array(%Array* %v55)
  %v61 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_ENV_4.box to i64))
  %v62 = call %Slot @t2_concat_s(%Slot %v61, %Slot %v59)
  call void @t2_drop(%Slot %v59)
  %v64 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_ENV_6, i64 0, i64 0), i64 4)
  %v65 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_ENV_6.box to i64))
  %v66 = call %Slot @t2_concat_s(%Slot %v62, %Slot %v65)
  call void @t2_drop(%Slot %v62)
  %v68 = load %Slot, %Slot* %v1
  %v69 = call %Slot @t2_stringify(%Slot %v68)
  %v70 = call %Slot @t2_concat_s(%Slot %v66, %Slot %v69)
  call void @t2_drop(%Slot %v66)
  call void @t2_drop(%Slot %v69)
  %v73 = call %Slot @t2_stringify(%Slot %v70)
  call void @t2_drop(%Slot %v70)
  %v75 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_ENV_7, i64 0, i64 0), i64 6)
  %v76 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_ENV_7.box to i64))
  %v77 = call %Slot @t2_concat_s(%Slot %v73, %Slot %v76)
  call void @t2_drop(%Slot %v73)
  %v79 = call %Slot @t2_stringify(%Slot %v77)
  call void @t2_drop(%Slot %v77)
  %v81 = load %Slot, %Slot* %v0
  %v82 = call %Slot @t2_stringify(%Slot %v81)
  %v83 = call %Slot @t2_concat_s(%Slot %v79, %Slot %v82)
  call void @t2_drop(%Slot %v79)
  call void @t2_drop(%Slot %v82)
  %v86 = call %Slot @t2_stringify(%Slot %v83)
  call void @t2_drop(%Slot %v83)
  %v88 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_ENV_8, i64 0, i64 0), i64 2)
  %v89 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_ENV_8.box to i64))
  %v90 = call %Slot @t2_concat_s(%Slot %v86, %Slot %v89)
  call void @t2_drop(%Slot %v86)
  %v92 = call %Str @t2_str(i8* getelementptr ([35 x i8], [35 x i8]* @si_Chalk_Impl_ENV_9, i64 0, i64 0), i64 34)
  %v93 = call %Slot @t2_die_value(%Slot %v90, %Str %v92)
  call void @t2_drop(%Slot %v90)
  call void @t2_die_unwind_slot(%Slot %v93)
  call void @t2_drop(%Slot %v93)
  %v97 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v97)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v97
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v103 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v103)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v103
}

define internal %Slot @fi_Chalk_Impl_ENV_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_ENV_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::Hash
@si_Chalk_Impl_Hash_1 = private unnamed_addr constant [18 x i8] c"Chalk::Impl::Hash\00"
@si_Chalk_Impl_Hash_2 = private unnamed_addr constant [6 x i8] c"CLEAR\00"
@si_Chalk_Impl_Hash_3 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::Hash::%pair\00"
@si_Chalk_Impl_Hash_4 = private unnamed_addr constant [28 x i8] c"Chalk::Impl::Hash::@pending\00"
@si_Chalk_Impl_Hash_5 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::Hash::DELETE\00"
@si_Chalk_Impl_Hash_6 = private unnamed_addr constant [7 x i8] c"DELETE\00"
@si_Chalk_Impl_Hash_7 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::Hash::EXISTS\00"
@si_Chalk_Impl_Hash_8 = private unnamed_addr constant [7 x i8] c"EXISTS\00"
@si_Chalk_Impl_Hash_9 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::Hash::FETCH\00"
@si_Chalk_Impl_Hash_10 = private unnamed_addr constant [6 x i8] c"FETCH\00"
@si_Chalk_Impl_Hash_11 = private unnamed_addr constant [9 x i8] c"FIRSTKEY\00"
@si_Chalk_Impl_Hash_12 = private unnamed_addr constant [27 x i8] c"Chalk::Impl::Hash::NEXTKEY\00"
@si_Chalk_Impl_Hash_13 = private unnamed_addr constant [8 x i8] c"NEXTKEY\00"
@si_Chalk_Impl_Hash_14 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::Hash::STORE\00"
@si_Chalk_Impl_Hash_15 = private unnamed_addr constant [6 x i8] c"STORE\00"
@si_Chalk_Impl_Hash_16 = private unnamed_addr constant [62 x i8] c"Unrecognized parameters for \22Chalk::Impl::Hash\22 constructor: \00"
@si_Chalk_Impl_Hash_16.box = private constant %Str { i8* getelementptr ([62 x i8], [62 x i8]* @si_Chalk_Impl_Hash_16, i64 0, i64 0), i64 61, i8 0 }
@si_Chalk_Impl_Hash_17 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_Hash_17.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Hash_17, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_Hash_18 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_Hash_18.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_Hash_18, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_Hash_19 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_Hash_19.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_Hash_19, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_Hash_20 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_Hash_20.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Hash_20, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_Hash_21 = private unnamed_addr constant [36 x i8] c" at Chalk::Impl::Hash::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_Hash_CLEAR(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_3, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  call void @t2_dup(%Slot %v4)
  call void @t2_hassign(%Slot %v4, %Array* %v2)
  call void @t2_drop(%Slot %v4)
  call void @t2_drop_array(%Array* %v2)
  %v9 = call %Array* @t2_new_array()
  %v10 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Hash_4, i64 0, i64 0), i64 27)
  %v11 = call %Slot @t2_hget(%Slot %a0, %Str %v10)
  %v12 = call %Array* @t2_aderef(%Slot %v11)
  call void @t2_dup_array(%Array* %v12)
  call void @t2_aassign(%Array* %v12, %Array* %v9)
  call void @t2_drop_array(%Array* %v12)
  call void @t2_drop_array(%Array* %v9)
  %v17 = call %Array* @t2_new_array()
  %v18 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v17, %Array* %v18)
  call void @t2_drop_array(%Array* %v18)
  %v21 = call %Slot @t2_aref(%Array* %v17)
  %v22 = call %Slot @t2_slot(i8 0, i64 0)
  %v23 = select i1 %v0, %Slot %v21, %Slot %v22
  call void @t2_dup(%Slot %v23)
  call void @t2_drop_array(%Array* %v17)
  ret %Slot %v23
}

define internal %Slot @fi_Chalk_Impl_Hash_CLEAR_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %so.c = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 17)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_Hash_2, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_Hash_CLEAR(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_Hash_DELETE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_3, i64 0, i64 0), i64 24)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  call void @t2_dup(%Slot %v3)
  %v5 = call %Str @t2_slot_key(%Slot %a1)
  %v6 = call %Slot @t2_hdelete(%Slot %v3, %Str %v5)
  call void @t2_drop(%Slot %v3)
  call void @t2_drop_str(%Str %v5)
  ret %Slot %v6
}

define internal %Slot @fi_Chalk_Impl_Hash_DELETE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_Hash_5, i64 0, i64 0), i64 25)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 17)
  %so.m = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_Hash_6, i64 0, i64 0), i64 6)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_Hash_DELETE(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_Hash_EXISTS(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_3, i64 0, i64 0), i64 24)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_slot_key(%Slot %a1)
  %v5 = call i1 @t2_hexists(%Slot %v3, %Str %v4)
  call void @t2_drop_str(%Str %v4)
  %v7 = call %Slot @t2_box_bool(i1 %v5)
  ret %Slot %v7
}

define internal %Slot @fi_Chalk_Impl_Hash_EXISTS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_Hash_7, i64 0, i64 0), i64 25)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 17)
  %so.m = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_Hash_8, i64 0, i64 0), i64 6)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_Hash_EXISTS(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_Hash_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_3, i64 0, i64 0), i64 24)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_slot_key(%Slot %a1)
  %v5 = call %Slot @t2_hget(%Slot %v3, %Str %v4)
  call void @t2_dup(%Slot %v5)
  call void @t2_drop_str(%Str %v4)
  ret %Slot %v5
}

define internal %Slot @fi_Chalk_Impl_Hash_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_9, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 17)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_Hash_10, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_Hash_FETCH(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_Hash_FIRSTKEY(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_3, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  call void @t2_dup(%Slot %v4)
  %v6 = call %Array* @t2_hkeys(%Slot %v4)
  call void @t2_drop(%Slot %v4)
  call void @t2_aappend(%Array* %v2, %Array* %v6)
  call void @t2_drop_array(%Array* %v6)
  %v10 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Hash_4, i64 0, i64 0), i64 27)
  %v11 = call %Slot @t2_hget(%Slot %a0, %Str %v10)
  %v12 = call %Array* @t2_aderef(%Slot %v11)
  call void @t2_dup_array(%Array* %v12)
  call void @t2_aassign(%Array* %v12, %Array* %v2)
  call void @t2_drop_array(%Array* %v2)
  %v16 = call %Slot @t2_ashift(%Array* %v12)
  call void @t2_drop_array(%Array* %v12)
  ret %Slot %v16
}

define internal %Slot @fi_Chalk_Impl_Hash_FIRSTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %so.c = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 17)
  %so.m = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_Impl_Hash_11, i64 0, i64 0), i64 8)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_Hash_FIRSTKEY(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_Hash_NEXTKEY(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Hash_4, i64 0, i64 0), i64 27)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Array* @t2_aderef(%Slot %v3)
  call void @t2_dup_array(%Array* %v4)
  %v6 = call %Slot @t2_ashift(%Array* %v4)
  call void @t2_drop_array(%Array* %v4)
  ret %Slot %v6
}

define internal %Slot @fi_Chalk_Impl_Hash_NEXTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_Hash_12, i64 0, i64 0), i64 26)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 17)
  %so.m = call %Str @t2_str(i8* getelementptr ([8 x i8], [8 x i8]* @si_Chalk_Impl_Hash_13, i64 0, i64 0), i64 7)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_Hash_NEXTKEY(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_Hash_STORE(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_slot_key(%Slot %a1)
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_3, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  call void @t2_dup(%Slot %v4)
  call void @t2_hset(%Slot %v4, %Str %v2, %Slot %a2)
  call void @t2_drop(%Slot %v4)
  call void @t2_drop_str(%Str %v2)
  %v9 = call %Array* @t2_new_array()
  %v10 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v9, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v13 = call %Slot @t2_aref(%Array* %v9)
  %v14 = call %Slot @t2_slot(i8 0, i64 0)
  %v15 = select i1 %v0, %Slot %v13, %Slot %v14
  call void @t2_dup(%Slot %v15)
  call void @t2_drop_array(%Array* %v9)
  ret %Slot %v15
}

define internal %Slot @fi_Chalk_Impl_Hash_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 2, i64 2, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_14, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 17)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_Hash_15, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  call void @t2_dup(%Slot %a2)
  %r = call %Slot @fi_Chalk_Impl_Hash_STORE(%Slot %a0, %Slot %a1, %Slot %a2)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  call void @t2_drop(%Slot %a2)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_Hash___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3) {
entry0:
  %v0.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v3, %Slot %a0)
  call void @t2_apush(%Array* %v3, %Slot %a1)
  call void @t2_apush(%Array* %v3, %Slot %a2)
  call void @t2_apush(%Array* %v3, %Slot %a3)
  %v8 = add i64 0, 0
  %v9 = call %Slot @t2_aget(%Array* %v3, i64 %v8)
  call void @t2_dup(%Slot %v9)
  call void @t2_cell_set(%Slot* %v0, %Slot %v9)
  %v12 = add i64 0, 1
  %v13 = call %Slot @t2_aget(%Array* %v3, i64 %v12)
  call void @t2_dup(%Slot %v13)
  call void @t2_drop(%Slot %v13)
  %v16 = add i64 0, 2
  %v17 = call %Slot @t2_aget(%Array* %v3, i64 %v16)
  call void @t2_dup(%Slot %v17)
  call void @t2_drop(%Slot %v17)
  %v20 = add i64 0, 3
  %v21 = call %Slot @t2_aget(%Array* %v3, i64 %v20)
  call void @t2_dup(%Slot %v21)
  call void @t2_drop_array(%Array* %v3)
  call void @t2_drop(%Slot %v21)
  %v25 = call %Slot @t2_hnew()
  %v26 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_Hash_3, i64 0, i64 0), i64 24)
  call void @t2_hset(%Slot %v9, %Str %v26, %Slot %v25)
  call void @t2_drop(%Slot %v25)
  %v29 = call %Array* @t2_new_array()
  %v30 = call %Slot @t2_aref(%Array* %v29)
  call void @t2_dup(%Slot %v30)
  call void @t2_drop_array(%Array* %v29)
  %v33 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Hash_4, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v9, %Str %v33, %Slot %v30)
  call void @t2_drop(%Slot %v9)
  call void @t2_drop(%Slot %v30)
  %v37 = call %Array* @t2_new_array()
  %v38 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v37, %Array* %v38)
  call void @t2_drop_array(%Array* %v38)
  %v41 = call %Slot @t2_aref(%Array* %v37)
  %v42 = call %Slot @t2_slot(i8 0, i64 0)
  %v43 = select i1 %v1, %Slot %v41, %Slot %v42
  call void @t2_dup(%Slot %v43)
  call void @t2_drop_array(%Array* %v37)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v43
}

define internal %Slot @fi_Chalk_Impl_Hash___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  call void @t2_dup(%Slot %a2)
  %a3 = call %Slot @t2_aget(%Array* %args, i64 3)
  call void @t2_dup(%Slot %a3)
  %r = call %Slot @fi_Chalk_Impl_Hash___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  call void @t2_drop(%Slot %a2)
  call void @t2_drop(%Slot %a3)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_Hash_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_Impl_Hash_1, i64 0, i64 0), i64 17)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  %v30 = add i64 0, 2
  %v31 = call %Slot @t2_aget(%Array* %v23, i64 %v30)
  call void @t2_dup(%Slot %v31)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v31)
  %v35 = load %Slot, %Slot* %v2
  %v36 = add i1 0, 0
  %v37 = add i1 0, 1
  store i1 %v36, i1* @t2_want
  store i1 %v37, i1* @t2_void
  %v39 = call %Slot @fi_Chalk_Impl_Hash___INITFIELDS(%Slot %v35, %Slot %v11, %Slot %v27, %Slot %v31)
  call void @t2_drop(%Slot %v27)
  call void @t2_drop(%Slot %v31)
  call void @t2_drop(%Slot %v39)
  %v43 = load i1, i1* @t2_dying
  br i1 %v43, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v45 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v45)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v45
cont2:
  %v50 = call i64 @t2_hcount(%Slot %v11)
  %v51 = call i1 @t2_truth_i64(i64 %v50)
  br i1 %v51, label %then3, label %else5
then3:
  %v52 = call %Str @t2_str(i8* getelementptr ([62 x i8], [62 x i8]* @si_Chalk_Impl_Hash_16, i64 0, i64 0), i64 61)
  %v53 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v55 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Hash_17, i64 0, i64 0), i64 2)
  %v56 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Hash_17.box to i64))
  %v57 = call %Slot @t2_join_s(%Slot %v56, %Array* %v53)
  call void @t2_drop_array(%Array* %v53)
  %v59 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Hash_16.box to i64))
  %v60 = call %Slot @t2_concat_s(%Slot %v59, %Slot %v57)
  call void @t2_drop(%Slot %v57)
  %v62 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_Hash_18, i64 0, i64 0), i64 4)
  %v63 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Hash_18.box to i64))
  %v64 = call %Slot @t2_concat_s(%Slot %v60, %Slot %v63)
  call void @t2_drop(%Slot %v60)
  %v66 = load %Slot, %Slot* %v1
  %v67 = call %Slot @t2_stringify(%Slot %v66)
  %v68 = call %Slot @t2_concat_s(%Slot %v64, %Slot %v67)
  call void @t2_drop(%Slot %v64)
  call void @t2_drop(%Slot %v67)
  %v71 = call %Slot @t2_stringify(%Slot %v68)
  call void @t2_drop(%Slot %v68)
  %v73 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_Hash_19, i64 0, i64 0), i64 6)
  %v74 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Hash_19.box to i64))
  %v75 = call %Slot @t2_concat_s(%Slot %v71, %Slot %v74)
  call void @t2_drop(%Slot %v71)
  %v77 = call %Slot @t2_stringify(%Slot %v75)
  call void @t2_drop(%Slot %v75)
  %v79 = load %Slot, %Slot* %v0
  %v80 = call %Slot @t2_stringify(%Slot %v79)
  %v81 = call %Slot @t2_concat_s(%Slot %v77, %Slot %v80)
  call void @t2_drop(%Slot %v77)
  call void @t2_drop(%Slot %v80)
  %v84 = call %Slot @t2_stringify(%Slot %v81)
  call void @t2_drop(%Slot %v81)
  %v86 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Hash_20, i64 0, i64 0), i64 2)
  %v87 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Hash_20.box to i64))
  %v88 = call %Slot @t2_concat_s(%Slot %v84, %Slot %v87)
  call void @t2_drop(%Slot %v84)
  %v90 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_Hash_21, i64 0, i64 0), i64 35)
  %v91 = call %Slot @t2_die_value(%Slot %v88, %Str %v90)
  call void @t2_drop(%Slot %v88)
  call void @t2_die_unwind_slot(%Slot %v91)
  call void @t2_drop(%Slot %v91)
  %v95 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v95)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v95
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v101 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v101)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v101
}

define internal %Slot @fi_Chalk_Impl_Hash_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_Hash_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::INC
@si_Chalk_Impl_INC_1 = private unnamed_addr constant [17 x i8] c"Chalk::Impl::INC\00"
@si_Chalk_Impl_INC_2 = private unnamed_addr constant [6 x i8] c"CLEAR\00"
@si_Chalk_Impl_INC_3 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::INC::refuse\00"
@si_Chalk_Impl_INC_4 = private unnamed_addr constant [29 x i8] c"chalk: refused at run time: \00"
@si_Chalk_Impl_INC_4.box = private constant %Str { i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_Impl_INC_4, i64 0, i64 0), i64 28, i8 0 }
@si_Chalk_Impl_INC_5 = private unnamed_addr constant [2 x i8] c"\0A\00"
@si_Chalk_Impl_INC_5.box = private constant %Str { i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_Impl_INC_5, i64 0, i64 0), i64 1, i8 0 }
@si_Chalk_Impl_INC_6 = private unnamed_addr constant [31 x i8] c"%INC emptied or assigned whole\00"
@si_Chalk_Impl_INC_6.box = private constant %Str { i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_Impl_INC_6, i64 0, i64 0), i64 30, i8 0 }
@si_Chalk_Impl_INC_7 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::INC::DELETE\00"
@si_Chalk_Impl_INC_8 = private unnamed_addr constant [7 x i8] c"DELETE\00"
@si_Chalk_Impl_INC_9 = private unnamed_addr constant [24 x i8] c"a delete from %INC (of \00"
@si_Chalk_Impl_INC_9.box = private constant %Str { i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_INC_9, i64 0, i64 0), i64 23, i8 0 }
@si_Chalk_Impl_INC_10 = private unnamed_addr constant [17 x i8] c": a load undone)\00"
@si_Chalk_Impl_INC_10.box = private constant %Str { i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_INC_10, i64 0, i64 0), i64 16, i8 0 }
@si_Chalk_Impl_INC_11 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::INC::EXISTS\00"
@si_Chalk_Impl_INC_12 = private unnamed_addr constant [7 x i8] c"EXISTS\00"
@si_Chalk_Impl_INC_13 = private unnamed_addr constant [28 x i8] c"Chalk::Impl::INC::%registry\00"
@si_Chalk_Impl_INC_14 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::INC::$whole\00"
@si_Chalk_Impl_INC_15 = private unnamed_addr constant [9 x i8] c"whether \00"
@si_Chalk_Impl_INC_15.box = private constant %Str { i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_Impl_INC_15, i64 0, i64 0), i64 8, i8 0 }
@si_Chalk_Impl_INC_16 = private unnamed_addr constant [55 x i8] c" is in %INC (a module chalk did not see loaded may be)\00"
@si_Chalk_Impl_INC_16.box = private constant %Str { i8* getelementptr ([55 x i8], [55 x i8]* @si_Chalk_Impl_INC_16, i64 0, i64 0), i64 54, i8 0 }
@si_Chalk_Impl_INC_17 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::INC::FETCH\00"
@si_Chalk_Impl_INC_18 = private unnamed_addr constant [6 x i8] c"FETCH\00"
@si_Chalk_Impl_INC_19 = private unnamed_addr constant [9 x i8] c"FIRSTKEY\00"
@si_Chalk_Impl_INC_20 = private unnamed_addr constant [64 x i8] c"the keys of %INC (which modules perl loaded is not all chalk's)\00"
@si_Chalk_Impl_INC_20.box = private constant %Str { i8* getelementptr ([64 x i8], [64 x i8]* @si_Chalk_Impl_INC_20, i64 0, i64 0), i64 63, i8 0 }
@si_Chalk_Impl_INC_21 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::INC::NEXTKEY\00"
@si_Chalk_Impl_INC_22 = private unnamed_addr constant [8 x i8] c"NEXTKEY\00"
@si_Chalk_Impl_INC_23 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::INC::STORE\00"
@si_Chalk_Impl_INC_24 = private unnamed_addr constant [6 x i8] c"STORE\00"
@si_Chalk_Impl_INC_25 = private unnamed_addr constant [23 x i8] c"a store into %INC (of \00"
@si_Chalk_Impl_INC_25.box = private constant %Str { i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_Impl_INC_25, i64 0, i64 0), i64 22, i8 0 }
@si_Chalk_Impl_INC_26 = private unnamed_addr constant [16 x i8] c": a load faked)\00"
@si_Chalk_Impl_INC_26.box = private constant %Str { i8* getelementptr ([16 x i8], [16 x i8]* @si_Chalk_Impl_INC_26, i64 0, i64 0), i64 15, i8 0 }
@si_Chalk_Impl_INC_27 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::INC::enter\00"
@si_Chalk_Impl_INC_28 = private unnamed_addr constant [6 x i8] c"enter\00"
@si_Chalk_Impl_INC_29 = private unnamed_addr constant [6 x i8] c"whole\00"
@si_Chalk_Impl_INC_30 = private unnamed_addr constant [77 x i8] c"Required parameter 'whole' is missing for \22Chalk::Impl::INC\22 constructor at \00"
@si_Chalk_Impl_INC_30.box = private constant %Str { i8* getelementptr ([77 x i8], [77 x i8]* @si_Chalk_Impl_INC_30, i64 0, i64 0), i64 76, i8 0 }
@si_Chalk_Impl_INC_31 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_INC_31.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INC_31, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_INC_32 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_INC_32.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INC_32, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_INC_33 = private unnamed_addr constant [44 x i8] c" at Chalk::Impl::INC::__INITFIELDS line 3.\0A\00"
@si_Chalk_Impl_INC_34 = private unnamed_addr constant [7 x i8] c"loaded\00"
@si_Chalk_Impl_INC_35 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::INC::$loaded\00"
@si_Chalk_Impl_INC_36 = private unnamed_addr constant [61 x i8] c"Unrecognized parameters for \22Chalk::Impl::INC\22 constructor: \00"
@si_Chalk_Impl_INC_36.box = private constant %Str { i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_INC_36, i64 0, i64 0), i64 60, i8 0 }
@si_Chalk_Impl_INC_37 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_INC_37.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INC_37, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_INC_38 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_INC_38.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_INC_38, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_INC_39 = private unnamed_addr constant [35 x i8] c" at Chalk::Impl::INC::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_INC_CLEAR(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_Impl_INC_6, i64 0, i64 0), i64 30)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_6.box to i64))
  %v4 = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v4)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
cont2:
  ret %Slot %v4
}

define internal %Slot @fi_Chalk_Impl_INC_CLEAR_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %so.c = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_INC_1, i64 0, i64 0), i64 16)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_INC_2, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_INC_CLEAR(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_DELETE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_INC_9, i64 0, i64 0), i64 23)
  %v3 = call %Slot @t2_stringify(%Slot %a1)
  %v4 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_9.box to i64))
  %v5 = call %Slot @t2_concat_s(%Slot %v4, %Slot %v3)
  call void @t2_drop(%Slot %v3)
  %v7 = call %Slot @t2_stringify(%Slot %v5)
  call void @t2_drop(%Slot %v5)
  %v9 = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_INC_10, i64 0, i64 0), i64 16)
  %v10 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_10.box to i64))
  %v11 = call %Slot @t2_concat_s(%Slot %v7, %Slot %v10)
  call void @t2_drop(%Slot %v7)
  %v13 = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v15 = load i1, i1* @t2_dying
  br i1 %v15, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v13)
  %v17 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v17)
  ret %Slot %v17
cont2:
  ret %Slot %v13
}

define internal %Slot @fi_Chalk_Impl_INC_DELETE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_INC_7, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_INC_1, i64 0, i64 0), i64 16)
  %so.m = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INC_8, i64 0, i64 0), i64 6)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_INC_DELETE(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_EXISTS(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_INC_13, i64 0, i64 0), i64 27)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_slot_key(%Slot %a1)
  %v5 = call i1 @t2_hexists(%Slot %v3, %Str %v4)
  call void @t2_drop_str(%Str %v4)
  br i1 %v5, label %then1, label %else2
then1:
  %v7 = add i1 0, 1
  %v8 = call %Slot @t2_box_bool(i1 %v7)
  %v9 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v9, %Slot %v8)
  %v11 = call %Slot @t2_aref(%Array* %v9)
  %v12 = select i1 %v0, %Slot %v11, %Slot %v8
  call void @t2_dup(%Slot %v12)
  call void @t2_drop_array(%Array* %v9)
  call void @t2_drop(%Slot %v8)
  br label %join8
else2:
  %v16 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_INC_14, i64 0, i64 0), i64 24)
  %v17 = call %Slot @t2_hget(%Slot %a0, %Str %v16)
  %v18 = call i1 @t2_truth_slot(%Slot %v17)
  br i1 %v18, label %then3, label %else4
then3:
  %v19 = add i1 0, 0
  %v20 = call %Slot @t2_box_bool(i1 %v19)
  %v21 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v21, %Slot %v20)
  %v23 = call %Slot @t2_aref(%Array* %v21)
  %v24 = select i1 %v0, %Slot %v23, %Slot %v20
  call void @t2_dup(%Slot %v24)
  call void @t2_drop_array(%Array* %v21)
  call void @t2_drop(%Slot %v20)
  br label %join7
else4:
  %v28 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_Impl_INC_15, i64 0, i64 0), i64 8)
  %v29 = call %Slot @t2_stringify(%Slot %a1)
  %v30 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_15.box to i64))
  %v31 = call %Slot @t2_concat_s(%Slot %v30, %Slot %v29)
  call void @t2_drop(%Slot %v29)
  %v33 = call %Slot @t2_stringify(%Slot %v31)
  call void @t2_drop(%Slot %v31)
  %v35 = call %Str @t2_str(i8* getelementptr ([55 x i8], [55 x i8]* @si_Chalk_Impl_INC_16, i64 0, i64 0), i64 54)
  %v36 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_16.box to i64))
  %v37 = call %Slot @t2_concat_s(%Slot %v33, %Slot %v36)
  call void @t2_drop(%Slot %v33)
  %v39 = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %v37)
  call void @t2_drop(%Slot %v37)
  %v41 = load i1, i1* @t2_dying
  br i1 %v41, label %unwind5, label %cont6
unwind5:
  call void @t2_drop(%Slot %v39)
  %v43 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v43)
  ret %Slot %v43
cont6:
  %v45 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v45, %Slot %v39)
  %v47 = call %Slot @t2_aref(%Array* %v45)
  %v48 = select i1 %v0, %Slot %v47, %Slot %v39
  call void @t2_dup(%Slot %v48)
  call void @t2_drop_array(%Array* %v45)
  call void @t2_drop(%Slot %v39)
  br label %join7
join7:
  %v52 = phi %Slot [ %v24, %then3 ], [ %v48, %cont6 ]
  br label %join8
join8:
  %v53 = phi %Slot [ %v12, %then1 ], [ %v52, %join7 ]
  ret %Slot %v53
}

define internal %Slot @fi_Chalk_Impl_INC_EXISTS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_INC_11, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_INC_1, i64 0, i64 0), i64 16)
  %so.m = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INC_12, i64 0, i64 0), i64 6)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_INC_EXISTS(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_INC_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $key
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_cell_set(%Slot* %v0, %Slot %a1)
  %v4 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v4)
  %v6 = add i1 0, 0
  %v7 = add i1 0, 0
  store i1 %v6, i1* @t2_want
  store i1 %v7, i1* @t2_void
  %v9 = call %Slot @fi_Chalk_Impl_INC_EXISTS(%Slot %a0, %Slot %v4)
  call void @t2_drop(%Slot %v4)
  %v11 = load i1, i1* @t2_dying
  br i1 %v11, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v9)
  %v13 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v13)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v13
cont2:
  %v16 = call i1 @t2_truth_slot(%Slot %v9)
  call void @t2_drop(%Slot %v9)
  br i1 %v16, label %then3, label %else4
then3:
  %v18 = add i64 0, 1
  %v19 = call %Slot @t2_box_i64(i64 %v18)
  br label %join5
else4:
  %v20 = call %Slot @t2_slot(i8 0, i64 0)
  br label %join5
join5:
  %v21 = phi %Slot [ %v19, %then3 ], [ %v20, %else4 ]
  call void @t2_dup(%Slot %v21)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v21
}

define internal %Slot @fi_Chalk_Impl_INC_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_INC_17, i64 0, i64 0), i64 23)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_INC_1, i64 0, i64 0), i64 16)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_INC_18, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_INC_FETCH(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_FIRSTKEY(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([64 x i8], [64 x i8]* @si_Chalk_Impl_INC_20, i64 0, i64 0), i64 63)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_20.box to i64))
  %v4 = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v4)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
cont2:
  ret %Slot %v4
}

define internal %Slot @fi_Chalk_Impl_INC_FIRSTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %so.c = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_INC_1, i64 0, i64 0), i64 16)
  %so.m = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_Impl_INC_19, i64 0, i64 0), i64 8)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_INC_FIRSTKEY(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_NEXTKEY(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([64 x i8], [64 x i8]* @si_Chalk_Impl_INC_20, i64 0, i64 0), i64 63)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_20.box to i64))
  %v4 = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v4)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
cont2:
  ret %Slot %v4
}

define internal %Slot @fi_Chalk_Impl_INC_NEXTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_INC_21, i64 0, i64 0), i64 25)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_INC_1, i64 0, i64 0), i64 16)
  %so.m = call %Str @t2_str(i8* getelementptr ([8 x i8], [8 x i8]* @si_Chalk_Impl_INC_22, i64 0, i64 0), i64 7)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_INC_NEXTKEY(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_STORE(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_Impl_INC_25, i64 0, i64 0), i64 22)
  %v3 = call %Slot @t2_stringify(%Slot %a1)
  %v4 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_25.box to i64))
  %v5 = call %Slot @t2_concat_s(%Slot %v4, %Slot %v3)
  call void @t2_drop(%Slot %v3)
  %v7 = call %Slot @t2_stringify(%Slot %v5)
  call void @t2_drop(%Slot %v5)
  %v9 = call %Str @t2_str(i8* getelementptr ([16 x i8], [16 x i8]* @si_Chalk_Impl_INC_26, i64 0, i64 0), i64 15)
  %v10 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_26.box to i64))
  %v11 = call %Slot @t2_concat_s(%Slot %v7, %Slot %v10)
  call void @t2_drop(%Slot %v7)
  %v13 = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v15 = load i1, i1* @t2_dying
  br i1 %v15, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v13)
  %v17 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v17)
  ret %Slot %v17
cont2:
  ret %Slot %v13
}

define internal %Slot @fi_Chalk_Impl_INC_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 2, i64 2, i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_INC_23, i64 0, i64 0), i64 23)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_INC_1, i64 0, i64 0), i64 16)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_INC_24, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  call void @t2_dup(%Slot %a2)
  %r = call %Slot @fi_Chalk_Impl_INC_STORE(%Slot %a0, %Slot %a1, %Slot %a2)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  call void @t2_drop(%Slot %a2)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC___DEFAULT_1(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Slot @t2_aref(%Array* %v2)
  call void @t2_dup(%Slot %v3)
  call void @t2_drop_array(%Array* %v2)
  ret %Slot %v3
}

define internal %Slot @fi_Chalk_Impl_INC___DEFAULT_1_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_INC___DEFAULT_1(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC___DEFAULT_2(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_INC_35, i64 0, i64 0), i64 25)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Array* @t2_aderef(%Slot %v3)
  call void @t2_dup_array(%Array* %v4)
  %v6 = call %Array* @t2_new_array()
  %v7 = add i64 0, 0
  br label %loop1
loop1:
  %v8 = phi %Array* [ %v6, %entry0 ], [ %v8, %body2 ]
  %v9 = phi i64 [ %v7, %entry0 ], [ %v19, %body2 ]
  %v10 = call i64 @t2_alen(%Array* %v4)
  %v11 = icmp sgt i64 %v10, %v9
  br i1 %v11, label %body2, label %exit3
body2:
  %v12 = call %Slot @t2_aget(%Array* %v4, i64 %v9)
  call void @t2_apush(%Array* %v8, %Slot %v12)
  %v14 = add i1 0, 1
  %v15 = call %Slot @t2_box_bool(i1 %v14)
  call void @t2_apush(%Array* %v8, %Slot %v15)
  call void @t2_drop(%Slot %v15)
  %v18 = add i64 0, 1
  %v19 = add i64 %v9, %v18
  br label %loop1
exit3:
  call void @t2_drop_array(%Array* %v4)
  %v21 = call %Array* @t2_new_array()
  %v22 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v22, %Array* %v8)
  call void @t2_drop_array(%Array* %v8)
  call void @t2_aappend(%Array* %v21, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v27 = call %Slot @t2_aref(%Array* %v21)
  call void @t2_dup(%Slot %v27)
  call void @t2_drop_array(%Array* %v21)
  ret %Slot %v27
}

define internal %Slot @fi_Chalk_Impl_INC___DEFAULT_2_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_INC___DEFAULT_2(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_INC___INITFIELDS(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = add i64 0, 3
  %v4 = call %Slot @t2_aget(%Array* %a0, i64 %v3)
  call void @t2_dup(%Slot %v4)
  %v6 = add i64 0, 2
  %v7 = call %Slot @t2_aget(%Array* %a0, i64 %v6)
  call void @t2_dup(%Slot %v7)
  %v9 = add i64 0, 1
  %v10 = call %Slot @t2_aget(%Array* %a0, i64 %v9)
  call void @t2_dup(%Slot %v10)
  %v12 = call %Array* @t2_new_array()
  %v13 = add i64 0, 0
  %v14 = call %Slot @t2_aget(%Array* %a0, i64 %v13)
  call void @t2_apush(%Array* %v12, %Slot %v14)
  call void @t2_apush(%Array* %v12, %Slot %v10)
  call void @t2_apush(%Array* %v12, %Slot %v7)
  call void @t2_apush(%Array* %v12, %Slot %v4)
  %v19 = add i64 0, 0
  %v20 = call %Slot @t2_aget(%Array* %v12, i64 %v19)
  call void @t2_dup(%Slot %v20)
  call void @t2_cell_set(%Slot* %v0, %Slot %v20)
  call void @t2_drop(%Slot %v20)
  %v24 = add i64 0, 1
  %v25 = call %Slot @t2_aget(%Array* %v12, i64 %v24)
  call void @t2_dup(%Slot %v25)
  call void @t2_drop(%Slot %v25)
  %v28 = add i64 0, 2
  %v29 = call %Slot @t2_aget(%Array* %v12, i64 %v28)
  call void @t2_dup(%Slot %v29)
  call void @t2_drop(%Slot %v29)
  %v32 = add i64 0, 3
  %v33 = call %Slot @t2_aget(%Array* %v12, i64 %v32)
  call void @t2_dup(%Slot %v33)
  call void @t2_drop_array(%Array* %v12)
  call void @t2_drop(%Slot %v33)
  %v37 = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_INC_29, i64 0, i64 0), i64 5)
  %v38 = call i1 @t2_hexists(%Slot %v10, %Str %v37)
  br i1 %v38, label %then1, label %else2
then1:
  call void @t2_drop(%Slot %v7)
  call void @t2_drop(%Slot %v4)
  br label %join4
else2:
  call void @t2_drop(%Slot %v10)
  %v42 = call %Str @t2_str(i8* getelementptr ([77 x i8], [77 x i8]* @si_Chalk_Impl_INC_30, i64 0, i64 0), i64 76)
  %v43 = call %Slot @t2_stringify(%Slot %v7)
  call void @t2_drop(%Slot %v7)
  %v45 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_30.box to i64))
  %v46 = call %Slot @t2_concat_s(%Slot %v45, %Slot %v43)
  call void @t2_drop(%Slot %v43)
  %v48 = call %Slot @t2_stringify(%Slot %v46)
  call void @t2_drop(%Slot %v46)
  %v50 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INC_31, i64 0, i64 0), i64 6)
  %v51 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_31.box to i64))
  %v52 = call %Slot @t2_concat_s(%Slot %v48, %Slot %v51)
  call void @t2_drop(%Slot %v48)
  %v54 = call %Slot @t2_stringify(%Slot %v52)
  call void @t2_drop(%Slot %v52)
  %v56 = call %Slot @t2_stringify(%Slot %v4)
  call void @t2_drop(%Slot %v4)
  %v58 = call %Slot @t2_concat_s(%Slot %v54, %Slot %v56)
  call void @t2_drop(%Slot %v54)
  call void @t2_drop(%Slot %v56)
  %v61 = call %Slot @t2_stringify(%Slot %v58)
  call void @t2_drop(%Slot %v58)
  %v63 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INC_32, i64 0, i64 0), i64 2)
  %v64 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_32.box to i64))
  %v65 = call %Slot @t2_concat_s(%Slot %v61, %Slot %v64)
  call void @t2_drop(%Slot %v61)
  %v67 = call %Str @t2_str(i8* getelementptr ([44 x i8], [44 x i8]* @si_Chalk_Impl_INC_33, i64 0, i64 0), i64 43)
  %v68 = call %Slot @t2_die_value(%Slot %v65, %Str %v67)
  call void @t2_drop(%Slot %v65)
  call void @t2_die_unwind_slot(%Slot %v68)
  call void @t2_drop(%Slot %v68)
  %v72 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v72)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v72
dead3:
  unreachable
join4:
  %v75 = call %Slot @t2_hdelete(%Slot %v10, %Str %v37)
  %v76 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v76)
  %v78 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_INC_14, i64 0, i64 0), i64 24)
  call void @t2_hset(%Slot %v76, %Str %v78, %Slot %v75)
  call void @t2_drop(%Slot %v75)
  %v81 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INC_34, i64 0, i64 0), i64 6)
  %v82 = call i1 @t2_hexists(%Slot %v10, %Str %v81)
  br i1 %v82, label %then5, label %else6
then5:
  %v83 = call %Slot @t2_hdelete(%Slot %v10, %Str %v81)
  call void @t2_drop(%Slot %v10)
  br label %join9
else6:
  call void @t2_drop(%Slot %v10)
  %v86 = load %Slot, %Slot* %v0
  %v87 = call %Slot @fi_Chalk_Impl_INC___DEFAULT_1(%Slot %v86)
  %v88 = load i1, i1* @t2_dying
  br i1 %v88, label %unwind7, label %cont8
unwind7:
  call void @t2_drop(%Slot %v87)
  call void @t2_drop(%Slot %v76)
  %v91 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v91)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v91
cont8:
  br label %join9
join9:
  %v94 = phi %Slot [ %v83, %then5 ], [ %v87, %cont8 ]
  %v95 = call %Str @t2_str(i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_INC_35, i64 0, i64 0), i64 25)
  call void @t2_hset(%Slot %v76, %Str %v95, %Slot %v94)
  call void @t2_drop(%Slot %v94)
  %v98 = load %Slot, %Slot* %v0
  %v99 = add i1 0, 1
  %v100 = add i1 0, 0
  store i1 %v99, i1* @t2_want
  store i1 %v100, i1* @t2_void
  %v102 = call %Slot @fi_Chalk_Impl_INC___DEFAULT_2(%Slot %v98)
  %v103 = load i1, i1* @t2_dying
  br i1 %v103, label %unwind10, label %cont11
unwind10:
  call void @t2_drop(%Slot %v102)
  call void @t2_drop(%Slot %v76)
  %v106 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v106)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v106
cont11:
  %v109 = call %Slot @t2_hnew()
  %v110 = call %Array* @t2_new_array()
  %v111 = call %Array* @t2_aderef(%Slot %v102)
  call void @t2_aappend(%Array* %v110, %Array* %v111)
  call void @t2_drop(%Slot %v102)
  call void @t2_hfroma(%Slot %v109, %Array* %v110)
  call void @t2_drop_array(%Array* %v110)
  %v116 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_INC_13, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v76, %Str %v116, %Slot %v109)
  call void @t2_drop(%Slot %v76)
  call void @t2_drop(%Slot %v109)
  %v120 = call %Array* @t2_new_array()
  %v121 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v120, %Array* %v121)
  call void @t2_drop_array(%Array* %v121)
  %v124 = call %Slot @t2_aref(%Array* %v120)
  %v125 = call %Slot @t2_slot(i8 0, i64 0)
  %v126 = select i1 %v1, %Slot %v124, %Slot %v125
  call void @t2_dup(%Slot %v126)
  call void @t2_drop_array(%Array* %v120)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v126
}

define internal %Slot @fi_Chalk_Impl_INC___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_INC___INITFIELDS(%Array* %args)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_INC_enter(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = add i1 0, 1
  %v3 = call %Slot @t2_box_bool(i1 %v2)
  %v4 = call %Str @t2_slot_key(%Slot %a1)
  %v5 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_INC_13, i64 0, i64 0), i64 27)
  %v6 = call %Slot @t2_hget(%Slot %a0, %Str %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_hset(%Slot %v6, %Str %v4, %Slot %v3)
  call void @t2_drop(%Slot %v6)
  call void @t2_drop_str(%Str %v4)
  call void @t2_drop(%Slot %v3)
  %v12 = call %Slot @t2_box_bool(i1 %v2)
  ret %Slot %v12
}

define internal %Slot @fi_Chalk_Impl_INC_enter_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_INC_27, i64 0, i64 0), i64 23)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_INC_1, i64 0, i64 0), i64 16)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_INC_28, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_INC_enter(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_INC_1, i64 0, i64 0), i64 16)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  call void @t2_drop(%Slot %v27)
  %v31 = add i64 0, 2
  %v32 = call %Slot @t2_aget(%Array* %v23, i64 %v31)
  call void @t2_dup(%Slot %v32)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v32)
  call void @t2_drop(%Slot %v32)
  %v37 = call %Array* @t2_new_args()
  %v38 = call %Slot @t2_sref(%Slot* %v2)
  call void @t2_apush_alias(%Array* %v37, %Slot %v38)
  %v40 = call %Slot @t2_fresh(%Slot %v11)
  call void @t2_apush_alias(%Array* %v37, %Slot %v40)
  call void @t2_drop(%Slot %v40)
  %v43 = call %Slot @t2_sref(%Slot* %v1)
  call void @t2_apush_alias(%Array* %v37, %Slot %v43)
  %v45 = call %Slot @t2_sref(%Slot* %v0)
  call void @t2_apush_alias(%Array* %v37, %Slot %v45)
  %v47 = add i1 0, 0
  %v48 = add i1 0, 1
  store i1 %v47, i1* @t2_want
  store i1 %v48, i1* @t2_void
  %v50 = call %Slot @fi_Chalk_Impl_INC___INITFIELDS(%Array* %v37)
  call void @t2_drop_array(%Array* %v37)
  call void @t2_drop(%Slot %v50)
  %v53 = load i1, i1* @t2_dying
  br i1 %v53, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v55 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v55)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v55
cont2:
  %v60 = call i64 @t2_hcount(%Slot %v11)
  %v61 = call i1 @t2_truth_i64(i64 %v60)
  br i1 %v61, label %then3, label %else5
then3:
  %v62 = call %Str @t2_str(i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_INC_36, i64 0, i64 0), i64 60)
  %v63 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v65 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INC_37, i64 0, i64 0), i64 2)
  %v66 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_37.box to i64))
  %v67 = call %Slot @t2_join_s(%Slot %v66, %Array* %v63)
  call void @t2_drop_array(%Array* %v63)
  %v69 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_36.box to i64))
  %v70 = call %Slot @t2_concat_s(%Slot %v69, %Slot %v67)
  call void @t2_drop(%Slot %v67)
  %v72 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_INC_38, i64 0, i64 0), i64 4)
  %v73 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_38.box to i64))
  %v74 = call %Slot @t2_concat_s(%Slot %v70, %Slot %v73)
  call void @t2_drop(%Slot %v70)
  %v76 = load %Slot, %Slot* %v1
  %v77 = call %Slot @t2_stringify(%Slot %v76)
  %v78 = call %Slot @t2_concat_s(%Slot %v74, %Slot %v77)
  call void @t2_drop(%Slot %v74)
  call void @t2_drop(%Slot %v77)
  %v81 = call %Slot @t2_stringify(%Slot %v78)
  call void @t2_drop(%Slot %v78)
  %v83 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INC_31, i64 0, i64 0), i64 6)
  %v84 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_31.box to i64))
  %v85 = call %Slot @t2_concat_s(%Slot %v81, %Slot %v84)
  call void @t2_drop(%Slot %v81)
  %v87 = call %Slot @t2_stringify(%Slot %v85)
  call void @t2_drop(%Slot %v85)
  %v89 = load %Slot, %Slot* %v0
  %v90 = call %Slot @t2_stringify(%Slot %v89)
  %v91 = call %Slot @t2_concat_s(%Slot %v87, %Slot %v90)
  call void @t2_drop(%Slot %v87)
  call void @t2_drop(%Slot %v90)
  %v94 = call %Slot @t2_stringify(%Slot %v91)
  call void @t2_drop(%Slot %v91)
  %v96 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INC_32, i64 0, i64 0), i64 2)
  %v97 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_32.box to i64))
  %v98 = call %Slot @t2_concat_s(%Slot %v94, %Slot %v97)
  call void @t2_drop(%Slot %v94)
  %v100 = call %Str @t2_str(i8* getelementptr ([35 x i8], [35 x i8]* @si_Chalk_Impl_INC_39, i64 0, i64 0), i64 34)
  %v101 = call %Slot @t2_die_value(%Slot %v98, %Str %v100)
  call void @t2_drop(%Slot %v98)
  call void @t2_die_unwind_slot(%Slot %v101)
  call void @t2_drop(%Slot %v101)
  %v105 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v105)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v105
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v111 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v111)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v111
}

define internal %Slot @fi_Chalk_Impl_INC_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_INC_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INC_refuse(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_Impl_INC_4, i64 0, i64 0), i64 28)
  %v3 = call %Slot @t2_stringify(%Slot %a0)
  %v4 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_4.box to i64))
  %v5 = call %Slot @t2_concat_s(%Slot %v4, %Slot %v3)
  call void @t2_drop(%Slot %v3)
  %v7 = call %Slot @t2_stringify(%Slot %v5)
  call void @t2_drop(%Slot %v5)
  %v9 = call %Str @t2_str(i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_Impl_INC_5, i64 0, i64 0), i64 1)
  %v10 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INC_5.box to i64))
  %v11 = call %Slot @t2_concat_s(%Slot %v7, %Slot %v10)
  call void @t2_drop(%Slot %v7)
  %v13 = call %Slot @t2_stringify(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v15 = call %Str @t2_slot_str_own(%Slot %v13)
  call void @t2_drop(%Slot %v13)
  call void @t2_eprint(%Str %v15)
  call void @t2_drop_str(%Str %v15)
  %v19 = add i64 0, 1
  %v20 = add i64 0, 255
  call void @t2_exit_sub(i64 %v20)
  unreachable
dead1:
  unreachable
}

define internal %Slot @fi_Chalk_Impl_INC_refuse_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 0, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_INC_3, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_INC_refuse(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::INPUT_RECORD_SEPARATOR
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_1 = private unnamed_addr constant [36 x i8] c"Chalk::Impl::INPUT_RECORD_SEPARATOR\00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_2 = private unnamed_addr constant [6 x i8] c"FETCH\00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_3 = private unnamed_addr constant [43 x i8] c"Chalk::Impl::INPUT_RECORD_SEPARATOR::STORE\00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_4 = private unnamed_addr constant [6 x i8] c"STORE\00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_5 = private unnamed_addr constant [80 x i8] c"Unrecognized parameters for \22Chalk::Impl::INPUT_RECORD_SEPARATOR\22 constructor: \00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_5.box = private constant %Str { i8* getelementptr ([80 x i8], [80 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_5, i64 0, i64 0), i64 79, i8 0 }
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_6 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_6.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_6, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_7 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_7.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_7, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_8 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_8.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_8, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_9 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_9.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_9, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_INPUT_RECORD_SEPARATOR_10 = private unnamed_addr constant [54 x i8] c" at Chalk::Impl::INPUT_RECORD_SEPARATOR::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_rs_get()
  %v3 = load i1, i1* @t2_dying
  br i1 %v3, label %unwind1, label %cont2
unwind1:
  %v4 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v4)
  ret %Slot %v4
cont2:
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %so.c = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_1, i64 0, i64 0), i64 35)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_2, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_FETCH(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $value
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_cell_set(%Slot* %v0, %Slot %a1)
  %v4 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v4)
  call void @t2_rs_set(%Slot %v4)
  %v6 = call %Slot @t2_slot(i8 0, i64 0)
  %v7 = load i1, i1* @t2_dying
  br i1 %v7, label %unwind1, label %cont2
unwind1:
  %v8 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v8)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v8
cont2:
  %v11 = call %Array* @t2_new_array()
  %v12 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v11, %Array* %v12)
  call void @t2_drop_array(%Array* %v12)
  %v15 = call %Slot @t2_aref(%Array* %v11)
  %v16 = call %Slot @t2_slot(i8 0, i64 0)
  %v17 = select i1 %v1, %Slot %v15, %Slot %v16
  call void @t2_dup(%Slot %v17)
  call void @t2_drop_array(%Array* %v11)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v17
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([43 x i8], [43 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_3, i64 0, i64 0), i64 42)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_1, i64 0, i64 0), i64 35)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_4, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_STORE(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR___INITFIELDS() {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v2, %Array* %v3)
  call void @t2_drop_array(%Array* %v3)
  %v6 = call %Slot @t2_aref(%Array* %v2)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  %v8 = select i1 %v0, %Slot %v6, %Slot %v7
  call void @t2_dup(%Slot %v8)
  call void @t2_drop_array(%Array* %v2)
  ret %Slot %v8
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR___INITFIELDS()
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_1, i64 0, i64 0), i64 35)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  call void @t2_drop(%Slot %v27)
  %v31 = add i64 0, 2
  %v32 = call %Slot @t2_aget(%Array* %v23, i64 %v31)
  call void @t2_dup(%Slot %v32)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v32)
  call void @t2_drop(%Slot %v32)
  %v37 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v37)
  call void @t2_drop(%Slot %v37)
  %v40 = add i1 0, 0
  %v41 = add i1 0, 1
  store i1 %v40, i1* @t2_want
  store i1 %v41, i1* @t2_void
  %v43 = call %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR___INITFIELDS()
  call void @t2_drop(%Slot %v43)
  %v45 = load i1, i1* @t2_dying
  br i1 %v45, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v47 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v47)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v47
cont2:
  %v52 = call i64 @t2_hcount(%Slot %v11)
  %v53 = call i1 @t2_truth_i64(i64 %v52)
  br i1 %v53, label %then3, label %else5
then3:
  %v54 = call %Str @t2_str(i8* getelementptr ([80 x i8], [80 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_5, i64 0, i64 0), i64 79)
  %v55 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v57 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_6, i64 0, i64 0), i64 2)
  %v58 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_6.box to i64))
  %v59 = call %Slot @t2_join_s(%Slot %v58, %Array* %v55)
  call void @t2_drop_array(%Array* %v55)
  %v61 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_5.box to i64))
  %v62 = call %Slot @t2_concat_s(%Slot %v61, %Slot %v59)
  call void @t2_drop(%Slot %v59)
  %v64 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_7, i64 0, i64 0), i64 4)
  %v65 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_7.box to i64))
  %v66 = call %Slot @t2_concat_s(%Slot %v62, %Slot %v65)
  call void @t2_drop(%Slot %v62)
  %v68 = load %Slot, %Slot* %v1
  %v69 = call %Slot @t2_stringify(%Slot %v68)
  %v70 = call %Slot @t2_concat_s(%Slot %v66, %Slot %v69)
  call void @t2_drop(%Slot %v66)
  call void @t2_drop(%Slot %v69)
  %v73 = call %Slot @t2_stringify(%Slot %v70)
  call void @t2_drop(%Slot %v70)
  %v75 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_8, i64 0, i64 0), i64 6)
  %v76 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_8.box to i64))
  %v77 = call %Slot @t2_concat_s(%Slot %v73, %Slot %v76)
  call void @t2_drop(%Slot %v73)
  %v79 = call %Slot @t2_stringify(%Slot %v77)
  call void @t2_drop(%Slot %v77)
  %v81 = load %Slot, %Slot* %v0
  %v82 = call %Slot @t2_stringify(%Slot %v81)
  %v83 = call %Slot @t2_concat_s(%Slot %v79, %Slot %v82)
  call void @t2_drop(%Slot %v79)
  call void @t2_drop(%Slot %v82)
  %v86 = call %Slot @t2_stringify(%Slot %v83)
  call void @t2_drop(%Slot %v83)
  %v88 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_9, i64 0, i64 0), i64 2)
  %v89 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_9.box to i64))
  %v90 = call %Slot @t2_concat_s(%Slot %v86, %Slot %v89)
  call void @t2_drop(%Slot %v86)
  %v92 = call %Str @t2_str(i8* getelementptr ([54 x i8], [54 x i8]* @si_Chalk_Impl_INPUT_RECORD_SEPARATOR_10, i64 0, i64 0), i64 53)
  %v93 = call %Slot @t2_die_value(%Slot %v90, %Str %v92)
  call void @t2_drop(%Slot %v90)
  call void @t2_die_unwind_slot(%Slot %v93)
  call void @t2_drop(%Slot %v93)
  %v97 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v97)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v97
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v103 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v103)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v103
}

define internal %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_INPUT_RECORD_SEPARATOR_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::OS_ERROR
@si_Chalk_Impl_OS_ERROR_1 = private unnamed_addr constant [22 x i8] c"Chalk::Impl::OS_ERROR\00"
@si_Chalk_Impl_OS_ERROR_2 = private unnamed_addr constant [6 x i8] c"FETCH\00"
@si_Chalk_Impl_OS_ERROR_3 = private unnamed_addr constant [29 x i8] c"Chalk::Impl::OS_ERROR::STORE\00"
@si_Chalk_Impl_OS_ERROR_4 = private unnamed_addr constant [6 x i8] c"STORE\00"
@si_Chalk_Impl_OS_ERROR_5 = private unnamed_addr constant [66 x i8] c"Unrecognized parameters for \22Chalk::Impl::OS_ERROR\22 constructor: \00"
@si_Chalk_Impl_OS_ERROR_5.box = private constant %Str { i8* getelementptr ([66 x i8], [66 x i8]* @si_Chalk_Impl_OS_ERROR_5, i64 0, i64 0), i64 65, i8 0 }
@si_Chalk_Impl_OS_ERROR_6 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_OS_ERROR_6.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_OS_ERROR_6, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_OS_ERROR_7 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_OS_ERROR_7.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_OS_ERROR_7, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_OS_ERROR_8 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_OS_ERROR_8.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_OS_ERROR_8, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_OS_ERROR_9 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_OS_ERROR_9.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_OS_ERROR_9, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_OS_ERROR_10 = private unnamed_addr constant [40 x i8] c" at Chalk::Impl::OS_ERROR::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_OS_ERROR_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_errno_str()
  %v3 = load i1, i1* @t2_dying
  br i1 %v3, label %unwind1, label %cont2
unwind1:
  %v4 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v4)
  ret %Slot %v4
cont2:
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %so.c = call %Str @t2_str(i8* getelementptr ([22 x i8], [22 x i8]* @si_Chalk_Impl_OS_ERROR_1, i64 0, i64 0), i64 21)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_OS_ERROR_2, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_OS_ERROR_FETCH(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $value
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_cell_set(%Slot* %v0, %Slot %a1)
  %v4 = load %Slot, %Slot* %v0
  %v5 = call i64 @t2_slot_i64(%Slot %v4)
  %v6.a0 = trunc i64 %v5 to i32
  call void @t2_set_errno(i32 %v6.a0)
  %v6 = call %Slot @t2_slot(i8 0, i64 0)
  %v7 = load i1, i1* @t2_dying
  br i1 %v7, label %unwind1, label %cont2
unwind1:
  %v8 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v8)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v8
cont2:
  %v11 = call %Array* @t2_new_array()
  %v12 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v11, %Array* %v12)
  call void @t2_drop_array(%Array* %v12)
  %v15 = call %Slot @t2_aref(%Array* %v11)
  %v16 = call %Slot @t2_slot(i8 0, i64 0)
  %v17 = select i1 %v1, %Slot %v15, %Slot %v16
  call void @t2_dup(%Slot %v17)
  call void @t2_drop_array(%Array* %v11)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v17
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_Impl_OS_ERROR_3, i64 0, i64 0), i64 28)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([22 x i8], [22 x i8]* @si_Chalk_Impl_OS_ERROR_1, i64 0, i64 0), i64 21)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_OS_ERROR_4, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_OS_ERROR_STORE(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR___INITFIELDS() {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v2, %Array* %v3)
  call void @t2_drop_array(%Array* %v3)
  %v6 = call %Slot @t2_aref(%Array* %v2)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  %v8 = select i1 %v0, %Slot %v6, %Slot %v7
  call void @t2_dup(%Slot %v8)
  call void @t2_drop_array(%Array* %v2)
  ret %Slot %v8
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_OS_ERROR___INITFIELDS()
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([22 x i8], [22 x i8]* @si_Chalk_Impl_OS_ERROR_1, i64 0, i64 0), i64 21)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  call void @t2_drop(%Slot %v27)
  %v31 = add i64 0, 2
  %v32 = call %Slot @t2_aget(%Array* %v23, i64 %v31)
  call void @t2_dup(%Slot %v32)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v32)
  call void @t2_drop(%Slot %v32)
  %v37 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v37)
  call void @t2_drop(%Slot %v37)
  %v40 = add i1 0, 0
  %v41 = add i1 0, 1
  store i1 %v40, i1* @t2_want
  store i1 %v41, i1* @t2_void
  %v43 = call %Slot @fi_Chalk_Impl_OS_ERROR___INITFIELDS()
  call void @t2_drop(%Slot %v43)
  %v45 = load i1, i1* @t2_dying
  br i1 %v45, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v47 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v47)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v47
cont2:
  %v52 = call i64 @t2_hcount(%Slot %v11)
  %v53 = call i1 @t2_truth_i64(i64 %v52)
  br i1 %v53, label %then3, label %else5
then3:
  %v54 = call %Str @t2_str(i8* getelementptr ([66 x i8], [66 x i8]* @si_Chalk_Impl_OS_ERROR_5, i64 0, i64 0), i64 65)
  %v55 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v57 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_OS_ERROR_6, i64 0, i64 0), i64 2)
  %v58 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_OS_ERROR_6.box to i64))
  %v59 = call %Slot @t2_join_s(%Slot %v58, %Array* %v55)
  call void @t2_drop_array(%Array* %v55)
  %v61 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_OS_ERROR_5.box to i64))
  %v62 = call %Slot @t2_concat_s(%Slot %v61, %Slot %v59)
  call void @t2_drop(%Slot %v59)
  %v64 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_OS_ERROR_7, i64 0, i64 0), i64 4)
  %v65 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_OS_ERROR_7.box to i64))
  %v66 = call %Slot @t2_concat_s(%Slot %v62, %Slot %v65)
  call void @t2_drop(%Slot %v62)
  %v68 = load %Slot, %Slot* %v1
  %v69 = call %Slot @t2_stringify(%Slot %v68)
  %v70 = call %Slot @t2_concat_s(%Slot %v66, %Slot %v69)
  call void @t2_drop(%Slot %v66)
  call void @t2_drop(%Slot %v69)
  %v73 = call %Slot @t2_stringify(%Slot %v70)
  call void @t2_drop(%Slot %v70)
  %v75 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_OS_ERROR_8, i64 0, i64 0), i64 6)
  %v76 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_OS_ERROR_8.box to i64))
  %v77 = call %Slot @t2_concat_s(%Slot %v73, %Slot %v76)
  call void @t2_drop(%Slot %v73)
  %v79 = call %Slot @t2_stringify(%Slot %v77)
  call void @t2_drop(%Slot %v77)
  %v81 = load %Slot, %Slot* %v0
  %v82 = call %Slot @t2_stringify(%Slot %v81)
  %v83 = call %Slot @t2_concat_s(%Slot %v79, %Slot %v82)
  call void @t2_drop(%Slot %v79)
  call void @t2_drop(%Slot %v82)
  %v86 = call %Slot @t2_stringify(%Slot %v83)
  call void @t2_drop(%Slot %v83)
  %v88 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_OS_ERROR_9, i64 0, i64 0), i64 2)
  %v89 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_OS_ERROR_9.box to i64))
  %v90 = call %Slot @t2_concat_s(%Slot %v86, %Slot %v89)
  call void @t2_drop(%Slot %v86)
  %v92 = call %Str @t2_str(i8* getelementptr ([40 x i8], [40 x i8]* @si_Chalk_Impl_OS_ERROR_10, i64 0, i64 0), i64 39)
  %v93 = call %Slot @t2_die_value(%Slot %v90, %Str %v92)
  call void @t2_drop(%Slot %v90)
  call void @t2_die_unwind_slot(%Slot %v93)
  call void @t2_drop(%Slot %v93)
  %v97 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v97)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v97
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v103 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v103)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v103
}

define internal %Slot @fi_Chalk_Impl_OS_ERROR_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_OS_ERROR_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::PROCESS_ID
@si_Chalk_Impl_PROCESS_ID_1 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::PROCESS_ID\00"
@si_Chalk_Impl_PROCESS_ID_2 = private unnamed_addr constant [6 x i8] c"FETCH\00"
@si_Chalk_Impl_PROCESS_ID_3 = private unnamed_addr constant [36 x i8] c"Chalk::Impl::PROCESS_ID::$is_stored\00"
@si_Chalk_Impl_PROCESS_ID_4 = private unnamed_addr constant [33 x i8] c"Chalk::Impl::PROCESS_ID::$stored\00"
@si_Chalk_Impl_PROCESS_ID_5 = private unnamed_addr constant [31 x i8] c"Chalk::Impl::PROCESS_ID::STORE\00"
@si_Chalk_Impl_PROCESS_ID_6 = private unnamed_addr constant [6 x i8] c"STORE\00"
@si_Chalk_Impl_PROCESS_ID_7 = private unnamed_addr constant [68 x i8] c"Unrecognized parameters for \22Chalk::Impl::PROCESS_ID\22 constructor: \00"
@si_Chalk_Impl_PROCESS_ID_7.box = private constant %Str { i8* getelementptr ([68 x i8], [68 x i8]* @si_Chalk_Impl_PROCESS_ID_7, i64 0, i64 0), i64 67, i8 0 }
@si_Chalk_Impl_PROCESS_ID_8 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_PROCESS_ID_8.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_PROCESS_ID_8, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_PROCESS_ID_9 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_PROCESS_ID_9.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_PROCESS_ID_9, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_PROCESS_ID_10 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_PROCESS_ID_10.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_PROCESS_ID_10, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_PROCESS_ID_11 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_PROCESS_ID_11.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_PROCESS_ID_11, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_PROCESS_ID_12 = private unnamed_addr constant [42 x i8] c" at Chalk::Impl::PROCESS_ID::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_PROCESS_ID_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_PROCESS_ID_3, i64 0, i64 0), i64 35)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call i1 @t2_truth_slot(%Slot %v3)
  br i1 %v4, label %then1, label %else2
then1:
  %v5 = call %Str @t2_str(i8* getelementptr ([33 x i8], [33 x i8]* @si_Chalk_Impl_PROCESS_ID_4, i64 0, i64 0), i64 32)
  %v6 = call %Slot @t2_hget(%Slot %a0, %Str %v5)
  %v7 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v7, %Slot %v6)
  %v9 = call %Slot @t2_aref(%Array* %v7)
  %v10 = select i1 %v0, %Slot %v9, %Slot %v6
  call void @t2_dup(%Slot %v10)
  call void @t2_drop_array(%Array* %v7)
  br label %join5
else2:
  %v13.r = call i32 @getpid()
  %v13.x = sext i32 %v13.r to i64
  %v13 = call %Slot @t2_box_i64(i64 %v13.x)
  %v14 = load i1, i1* @t2_dying
  br i1 %v14, label %unwind3, label %cont4
unwind3:
  %v15 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v15)
  ret %Slot %v15
cont4:
  call void @t2_dup(%Slot %v13)
  br label %join5
join5:
  %v18 = phi %Slot [ %v10, %then1 ], [ %v13, %cont4 ]
  ret %Slot %v18
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %so.c = call %Str @t2_str(i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_PROCESS_ID_1, i64 0, i64 0), i64 23)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_PROCESS_ID_2, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_PROCESS_ID_FETCH(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([33 x i8], [33 x i8]* @si_Chalk_Impl_PROCESS_ID_4, i64 0, i64 0), i64 32)
  call void @t2_hset(%Slot %a0, %Str %v2, %Slot %a1)
  %v4 = add i1 0, 1
  %v5 = call %Slot @t2_box_bool(i1 %v4)
  %v6 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_PROCESS_ID_3, i64 0, i64 0), i64 35)
  call void @t2_hset(%Slot %a0, %Str %v6, %Slot %v5)
  call void @t2_drop(%Slot %v5)
  %v9 = call %Array* @t2_new_array()
  %v10 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v9, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v13 = call %Slot @t2_aref(%Array* %v9)
  %v14 = call %Slot @t2_slot(i8 0, i64 0)
  %v15 = select i1 %v0, %Slot %v13, %Slot %v14
  call void @t2_dup(%Slot %v15)
  call void @t2_drop_array(%Array* %v9)
  ret %Slot %v15
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_Impl_PROCESS_ID_5, i64 0, i64 0), i64 30)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_PROCESS_ID_1, i64 0, i64 0), i64 23)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_PROCESS_ID_6, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_PROCESS_ID_STORE(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID___DEFAULT_1(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = add i1 0, 0
  %v3 = call %Slot @t2_box_bool(i1 %v2)
  ret %Slot %v3
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID___DEFAULT_1_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_PROCESS_ID___DEFAULT_1(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3) {
entry0:
  %v0.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v3, %Slot %a0)
  call void @t2_apush(%Array* %v3, %Slot %a1)
  call void @t2_apush(%Array* %v3, %Slot %a2)
  call void @t2_apush(%Array* %v3, %Slot %a3)
  %v8 = add i64 0, 0
  %v9 = call %Slot @t2_aget(%Array* %v3, i64 %v8)
  call void @t2_dup(%Slot %v9)
  call void @t2_cell_set(%Slot* %v0, %Slot %v9)
  %v12 = add i64 0, 1
  %v13 = call %Slot @t2_aget(%Array* %v3, i64 %v12)
  call void @t2_dup(%Slot %v13)
  call void @t2_drop(%Slot %v13)
  %v16 = add i64 0, 2
  %v17 = call %Slot @t2_aget(%Array* %v3, i64 %v16)
  call void @t2_dup(%Slot %v17)
  call void @t2_drop(%Slot %v17)
  %v20 = add i64 0, 3
  %v21 = call %Slot @t2_aget(%Array* %v3, i64 %v20)
  call void @t2_dup(%Slot %v21)
  call void @t2_drop_array(%Array* %v3)
  call void @t2_drop(%Slot %v21)
  %v25 = call %Slot @t2_slot(i8 0, i64 0)
  %v26 = call %Str @t2_str(i8* getelementptr ([33 x i8], [33 x i8]* @si_Chalk_Impl_PROCESS_ID_4, i64 0, i64 0), i64 32)
  call void @t2_hset(%Slot %v9, %Str %v26, %Slot %v25)
  %v28 = load %Slot, %Slot* %v0
  %v29 = call %Slot @fi_Chalk_Impl_PROCESS_ID___DEFAULT_1(%Slot %v28)
  %v30 = load i1, i1* @t2_dying
  br i1 %v30, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v29)
  call void @t2_drop(%Slot %v9)
  %v33 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v33)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v33
cont2:
  %v36 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_Impl_PROCESS_ID_3, i64 0, i64 0), i64 35)
  call void @t2_hset(%Slot %v9, %Str %v36, %Slot %v29)
  call void @t2_drop(%Slot %v9)
  call void @t2_drop(%Slot %v29)
  %v40 = call %Array* @t2_new_array()
  %v41 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v40, %Array* %v41)
  call void @t2_drop_array(%Array* %v41)
  %v44 = call %Slot @t2_aref(%Array* %v40)
  %v45 = select i1 %v1, %Slot %v44, %Slot %v25
  call void @t2_dup(%Slot %v45)
  call void @t2_drop_array(%Array* %v40)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v45
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  call void @t2_dup(%Slot %a2)
  %a3 = call %Slot @t2_aget(%Array* %args, i64 3)
  call void @t2_dup(%Slot %a3)
  %r = call %Slot @fi_Chalk_Impl_PROCESS_ID___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  call void @t2_drop(%Slot %a2)
  call void @t2_drop(%Slot %a3)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_PROCESS_ID_1, i64 0, i64 0), i64 23)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  %v30 = add i64 0, 2
  %v31 = call %Slot @t2_aget(%Array* %v23, i64 %v30)
  call void @t2_dup(%Slot %v31)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v31)
  %v35 = load %Slot, %Slot* %v2
  %v36 = add i1 0, 0
  %v37 = add i1 0, 1
  store i1 %v36, i1* @t2_want
  store i1 %v37, i1* @t2_void
  %v39 = call %Slot @fi_Chalk_Impl_PROCESS_ID___INITFIELDS(%Slot %v35, %Slot %v11, %Slot %v27, %Slot %v31)
  call void @t2_drop(%Slot %v27)
  call void @t2_drop(%Slot %v31)
  call void @t2_drop(%Slot %v39)
  %v43 = load i1, i1* @t2_dying
  br i1 %v43, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v45 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v45)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v45
cont2:
  %v50 = call i64 @t2_hcount(%Slot %v11)
  %v51 = call i1 @t2_truth_i64(i64 %v50)
  br i1 %v51, label %then3, label %else5
then3:
  %v52 = call %Str @t2_str(i8* getelementptr ([68 x i8], [68 x i8]* @si_Chalk_Impl_PROCESS_ID_7, i64 0, i64 0), i64 67)
  %v53 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v55 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_PROCESS_ID_8, i64 0, i64 0), i64 2)
  %v56 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_PROCESS_ID_8.box to i64))
  %v57 = call %Slot @t2_join_s(%Slot %v56, %Array* %v53)
  call void @t2_drop_array(%Array* %v53)
  %v59 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_PROCESS_ID_7.box to i64))
  %v60 = call %Slot @t2_concat_s(%Slot %v59, %Slot %v57)
  call void @t2_drop(%Slot %v57)
  %v62 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_PROCESS_ID_9, i64 0, i64 0), i64 4)
  %v63 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_PROCESS_ID_9.box to i64))
  %v64 = call %Slot @t2_concat_s(%Slot %v60, %Slot %v63)
  call void @t2_drop(%Slot %v60)
  %v66 = load %Slot, %Slot* %v1
  %v67 = call %Slot @t2_stringify(%Slot %v66)
  %v68 = call %Slot @t2_concat_s(%Slot %v64, %Slot %v67)
  call void @t2_drop(%Slot %v64)
  call void @t2_drop(%Slot %v67)
  %v71 = call %Slot @t2_stringify(%Slot %v68)
  call void @t2_drop(%Slot %v68)
  %v73 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_PROCESS_ID_10, i64 0, i64 0), i64 6)
  %v74 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_PROCESS_ID_10.box to i64))
  %v75 = call %Slot @t2_concat_s(%Slot %v71, %Slot %v74)
  call void @t2_drop(%Slot %v71)
  %v77 = call %Slot @t2_stringify(%Slot %v75)
  call void @t2_drop(%Slot %v75)
  %v79 = load %Slot, %Slot* %v0
  %v80 = call %Slot @t2_stringify(%Slot %v79)
  %v81 = call %Slot @t2_concat_s(%Slot %v77, %Slot %v80)
  call void @t2_drop(%Slot %v77)
  call void @t2_drop(%Slot %v80)
  %v84 = call %Slot @t2_stringify(%Slot %v81)
  call void @t2_drop(%Slot %v81)
  %v86 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_PROCESS_ID_11, i64 0, i64 0), i64 2)
  %v87 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_PROCESS_ID_11.box to i64))
  %v88 = call %Slot @t2_concat_s(%Slot %v84, %Slot %v87)
  call void @t2_drop(%Slot %v84)
  %v90 = call %Str @t2_str(i8* getelementptr ([42 x i8], [42 x i8]* @si_Chalk_Impl_PROCESS_ID_12, i64 0, i64 0), i64 41)
  %v91 = call %Slot @t2_die_value(%Slot %v88, %Str %v90)
  call void @t2_drop(%Slot %v88)
  call void @t2_die_unwind_slot(%Slot %v91)
  call void @t2_drop(%Slot %v91)
  %v95 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v95)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v95
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v101 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v101)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v101
}

define internal %Slot @fi_Chalk_Impl_PROCESS_ID_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_PROCESS_ID_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::REAL_USER_ID
@si_Chalk_Impl_REAL_USER_ID_1 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::REAL_USER_ID\00"
@si_Chalk_Impl_REAL_USER_ID_2 = private unnamed_addr constant [6 x i8] c"FETCH\00"
@si_Chalk_Impl_REAL_USER_ID_3 = private unnamed_addr constant [33 x i8] c"Chalk::Impl::REAL_USER_ID::STORE\00"
@si_Chalk_Impl_REAL_USER_ID_4 = private unnamed_addr constant [6 x i8] c"STORE\00"
@si_Chalk_Impl_REAL_USER_ID_5 = private unnamed_addr constant [70 x i8] c"Unrecognized parameters for \22Chalk::Impl::REAL_USER_ID\22 constructor: \00"
@si_Chalk_Impl_REAL_USER_ID_5.box = private constant %Str { i8* getelementptr ([70 x i8], [70 x i8]* @si_Chalk_Impl_REAL_USER_ID_5, i64 0, i64 0), i64 69, i8 0 }
@si_Chalk_Impl_REAL_USER_ID_6 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_REAL_USER_ID_6.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_REAL_USER_ID_6, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_REAL_USER_ID_7 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_REAL_USER_ID_7.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_REAL_USER_ID_7, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_REAL_USER_ID_8 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_REAL_USER_ID_8.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_REAL_USER_ID_8, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_REAL_USER_ID_9 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_REAL_USER_ID_9.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_REAL_USER_ID_9, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_REAL_USER_ID_10 = private unnamed_addr constant [44 x i8] c" at Chalk::Impl::REAL_USER_ID::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_REAL_USER_ID_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2.r = call i32 @getuid()
  %v2.x = zext i32 %v2.r to i64
  %v2 = call %Slot @t2_box_i64(i64 %v2.x)
  %v3 = load i1, i1* @t2_dying
  br i1 %v3, label %unwind1, label %cont2
unwind1:
  %v4 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v4)
  ret %Slot %v4
cont2:
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %so.c = call %Str @t2_str(i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_REAL_USER_ID_1, i64 0, i64 0), i64 25)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_REAL_USER_ID_2, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_REAL_USER_ID_FETCH(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $value
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_cell_set(%Slot* %v0, %Slot %a1)
  %v4 = load %Slot, %Slot* %v0
  %v5 = call i64 @t2_slot_i64(%Slot %v4)
  %v6 = add i64 0, -1
  %v7.a0 = trunc i64 %v5 to i32
  %v7.a1 = trunc i64 %v6 to i32
  %v7.r = call i32 @setreuid(i32 %v7.a0, i32 %v7.a1)
  %v7.x = sext i32 %v7.r to i64
  %v7 = call %Slot @t2_box_i64(i64 %v7.x)
  %v8 = load i1, i1* @t2_dying
  br i1 %v8, label %unwind1, label %cont2
unwind1:
  %v9 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v9)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v9
cont2:
  %v12 = call %Array* @t2_new_array()
  %v13 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v12, %Array* %v13)
  call void @t2_drop_array(%Array* %v13)
  %v16 = call %Slot @t2_aref(%Array* %v12)
  %v17 = call %Slot @t2_slot(i8 0, i64 0)
  %v18 = select i1 %v1, %Slot %v16, %Slot %v17
  call void @t2_dup(%Slot %v18)
  call void @t2_drop_array(%Array* %v12)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v18
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([33 x i8], [33 x i8]* @si_Chalk_Impl_REAL_USER_ID_3, i64 0, i64 0), i64 32)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_REAL_USER_ID_1, i64 0, i64 0), i64 25)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_REAL_USER_ID_4, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_REAL_USER_ID_STORE(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID___INITFIELDS() {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Array* @t2_new_array()
  %v3 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v2, %Array* %v3)
  call void @t2_drop_array(%Array* %v3)
  %v6 = call %Slot @t2_aref(%Array* %v2)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  %v8 = select i1 %v0, %Slot %v6, %Slot %v7
  call void @t2_dup(%Slot %v8)
  call void @t2_drop_array(%Array* %v2)
  ret %Slot %v8
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_REAL_USER_ID___INITFIELDS()
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_REAL_USER_ID_1, i64 0, i64 0), i64 25)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  call void @t2_drop(%Slot %v27)
  %v31 = add i64 0, 2
  %v32 = call %Slot @t2_aget(%Array* %v23, i64 %v31)
  call void @t2_dup(%Slot %v32)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v32)
  call void @t2_drop(%Slot %v32)
  %v37 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v37)
  call void @t2_drop(%Slot %v37)
  %v40 = add i1 0, 0
  %v41 = add i1 0, 1
  store i1 %v40, i1* @t2_want
  store i1 %v41, i1* @t2_void
  %v43 = call %Slot @fi_Chalk_Impl_REAL_USER_ID___INITFIELDS()
  call void @t2_drop(%Slot %v43)
  %v45 = load i1, i1* @t2_dying
  br i1 %v45, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v47 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v47)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v47
cont2:
  %v52 = call i64 @t2_hcount(%Slot %v11)
  %v53 = call i1 @t2_truth_i64(i64 %v52)
  br i1 %v53, label %then3, label %else5
then3:
  %v54 = call %Str @t2_str(i8* getelementptr ([70 x i8], [70 x i8]* @si_Chalk_Impl_REAL_USER_ID_5, i64 0, i64 0), i64 69)
  %v55 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v57 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_REAL_USER_ID_6, i64 0, i64 0), i64 2)
  %v58 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_REAL_USER_ID_6.box to i64))
  %v59 = call %Slot @t2_join_s(%Slot %v58, %Array* %v55)
  call void @t2_drop_array(%Array* %v55)
  %v61 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_REAL_USER_ID_5.box to i64))
  %v62 = call %Slot @t2_concat_s(%Slot %v61, %Slot %v59)
  call void @t2_drop(%Slot %v59)
  %v64 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_REAL_USER_ID_7, i64 0, i64 0), i64 4)
  %v65 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_REAL_USER_ID_7.box to i64))
  %v66 = call %Slot @t2_concat_s(%Slot %v62, %Slot %v65)
  call void @t2_drop(%Slot %v62)
  %v68 = load %Slot, %Slot* %v1
  %v69 = call %Slot @t2_stringify(%Slot %v68)
  %v70 = call %Slot @t2_concat_s(%Slot %v66, %Slot %v69)
  call void @t2_drop(%Slot %v66)
  call void @t2_drop(%Slot %v69)
  %v73 = call %Slot @t2_stringify(%Slot %v70)
  call void @t2_drop(%Slot %v70)
  %v75 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_REAL_USER_ID_8, i64 0, i64 0), i64 6)
  %v76 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_REAL_USER_ID_8.box to i64))
  %v77 = call %Slot @t2_concat_s(%Slot %v73, %Slot %v76)
  call void @t2_drop(%Slot %v73)
  %v79 = call %Slot @t2_stringify(%Slot %v77)
  call void @t2_drop(%Slot %v77)
  %v81 = load %Slot, %Slot* %v0
  %v82 = call %Slot @t2_stringify(%Slot %v81)
  %v83 = call %Slot @t2_concat_s(%Slot %v79, %Slot %v82)
  call void @t2_drop(%Slot %v79)
  call void @t2_drop(%Slot %v82)
  %v86 = call %Slot @t2_stringify(%Slot %v83)
  call void @t2_drop(%Slot %v83)
  %v88 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_REAL_USER_ID_9, i64 0, i64 0), i64 2)
  %v89 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_REAL_USER_ID_9.box to i64))
  %v90 = call %Slot @t2_concat_s(%Slot %v86, %Slot %v89)
  call void @t2_drop(%Slot %v86)
  %v92 = call %Str @t2_str(i8* getelementptr ([44 x i8], [44 x i8]* @si_Chalk_Impl_REAL_USER_ID_10, i64 0, i64 0), i64 43)
  %v93 = call %Slot @t2_die_value(%Slot %v90, %Str %v92)
  call void @t2_drop(%Slot %v90)
  call void @t2_die_unwind_slot(%Slot %v93)
  call void @t2_drop(%Slot %v93)
  %v97 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v97)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v97
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v103 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v103)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v103
}

define internal %Slot @fi_Chalk_Impl_REAL_USER_ID_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_REAL_USER_ID_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::SIG
@si_Chalk_Impl_SIG_1 = private unnamed_addr constant [17 x i8] c"Chalk::Impl::SIG\00"
@si_Chalk_Impl_SIG_2 = private unnamed_addr constant [6 x i8] c"CLEAR\00"
@si_Chalk_Impl_SIG_3 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::SIG::refuse\00"
@si_Chalk_Impl_SIG_4 = private unnamed_addr constant [29 x i8] c"chalk: refused at run time: \00"
@si_Chalk_Impl_SIG_4.box = private constant %Str { i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_Impl_SIG_4, i64 0, i64 0), i64 28, i8 0 }
@si_Chalk_Impl_SIG_5 = private unnamed_addr constant [2 x i8] c"\0A\00"
@si_Chalk_Impl_SIG_5.box = private constant %Str { i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_Impl_SIG_5, i64 0, i64 0), i64 1, i8 0 }
@si_Chalk_Impl_SIG_6 = private unnamed_addr constant [31 x i8] c"%SIG emptied or assigned whole\00"
@si_Chalk_Impl_SIG_6.box = private constant %Str { i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_Impl_SIG_6, i64 0, i64 0), i64 30, i8 0 }
@si_Chalk_Impl_SIG_7 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::SIG::DELETE\00"
@si_Chalk_Impl_SIG_8 = private unnamed_addr constant [7 x i8] c"DELETE\00"
@si_Chalk_Impl_SIG_9 = private unnamed_addr constant [27 x i8] c"Chalk::Impl::SIG::%handler\00"
@si_Chalk_Impl_SIG_10 = private unnamed_addr constant [25 x i8] c"Chalk::Impl::SIG::EXISTS\00"
@si_Chalk_Impl_SIG_11 = private unnamed_addr constant [7 x i8] c"EXISTS\00"
@si_Chalk_Impl_SIG_12 = private unnamed_addr constant [9 x i8] c"__WARN__\00"
@si_Chalk_Impl_SIG_12.box = private constant %Str { i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_Impl_SIG_12, i64 0, i64 0), i64 8, i8 0 }
@si_Chalk_Impl_SIG_13 = private unnamed_addr constant [8 x i8] c"__DIE__\00"
@si_Chalk_Impl_SIG_13.box = private constant %Str { i8* getelementptr ([8 x i8], [8 x i8]* @si_Chalk_Impl_SIG_13, i64 0, i64 0), i64 7, i8 0 }
@si_Chalk_Impl_SIG_14 = private unnamed_addr constant [25 x i8] c"an exists of the signal \00"
@si_Chalk_Impl_SIG_14.box = private constant %Str { i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_SIG_14, i64 0, i64 0), i64 24, i8 0 }
@si_Chalk_Impl_SIG_15 = private unnamed_addr constant [51 x i8] c" in %SIG (which signals there are is the system's)\00"
@si_Chalk_Impl_SIG_15.box = private constant %Str { i8* getelementptr ([51 x i8], [51 x i8]* @si_Chalk_Impl_SIG_15, i64 0, i64 0), i64 50, i8 0 }
@si_Chalk_Impl_SIG_16 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::SIG::FETCH\00"
@si_Chalk_Impl_SIG_17 = private unnamed_addr constant [6 x i8] c"FETCH\00"
@si_Chalk_Impl_SIG_18 = private unnamed_addr constant [9 x i8] c"FIRSTKEY\00"
@si_Chalk_Impl_SIG_19 = private unnamed_addr constant [59 x i8] c"the keys of %SIG (which signals there are is the system's)\00"
@si_Chalk_Impl_SIG_19.box = private constant %Str { i8* getelementptr ([59 x i8], [59 x i8]* @si_Chalk_Impl_SIG_19, i64 0, i64 0), i64 58, i8 0 }
@si_Chalk_Impl_SIG_20 = private unnamed_addr constant [26 x i8] c"Chalk::Impl::SIG::NEXTKEY\00"
@si_Chalk_Impl_SIG_21 = private unnamed_addr constant [8 x i8] c"NEXTKEY\00"
@si_Chalk_Impl_SIG_22 = private unnamed_addr constant [24 x i8] c"Chalk::Impl::SIG::STORE\00"
@si_Chalk_Impl_SIG_23 = private unnamed_addr constant [6 x i8] c"STORE\00"
@si_Chalk_Impl_SIG_24 = private unnamed_addr constant [61 x i8] c"Unrecognized parameters for \22Chalk::Impl::SIG\22 constructor: \00"
@si_Chalk_Impl_SIG_24.box = private constant %Str { i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_SIG_24, i64 0, i64 0), i64 60, i8 0 }
@si_Chalk_Impl_SIG_25 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_SIG_25.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_SIG_25, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_SIG_26 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_SIG_26.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_SIG_26, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_SIG_27 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_SIG_27.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_SIG_27, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_SIG_28 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_SIG_28.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_SIG_28, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_SIG_29 = private unnamed_addr constant [35 x i8] c" at Chalk::Impl::SIG::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_SIG_CLEAR(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_Impl_SIG_6, i64 0, i64 0), i64 30)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_6.box to i64))
  %v4 = call %Slot @fi_Chalk_Impl_SIG_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v4)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
cont2:
  ret %Slot %v4
}

define internal %Slot @fi_Chalk_Impl_SIG_CLEAR_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %so.c = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_SIG_1, i64 0, i64 0), i64 16)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_SIG_2, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_SIG_CLEAR(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_SIG_DELETE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_9, i64 0, i64 0), i64 26)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  call void @t2_dup(%Slot %v3)
  %v5 = call %Str @t2_slot_key(%Slot %a1)
  %v6 = call %Slot @t2_hdelete(%Slot %v3, %Str %v5)
  call void @t2_drop(%Slot %v3)
  call void @t2_drop_str(%Str %v5)
  ret %Slot %v6
}

define internal %Slot @fi_Chalk_Impl_SIG_DELETE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_SIG_7, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_SIG_1, i64 0, i64 0), i64 16)
  %so.m = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_SIG_8, i64 0, i64 0), i64 6)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_SIG_DELETE(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_SIG_EXISTS(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_9, i64 0, i64 0), i64 26)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_slot_key(%Slot %a1)
  %v5 = call i1 @t2_hexists(%Slot %v3, %Str %v4)
  call void @t2_drop_str(%Str %v4)
  br i1 %v5, label %then1, label %else2
then1:
  %v7 = add i1 0, 1
  %v8 = call %Slot @t2_box_bool(i1 %v7)
  %v9 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v9, %Slot %v8)
  %v11 = call %Slot @t2_aref(%Array* %v9)
  %v12 = select i1 %v0, %Slot %v11, %Slot %v8
  call void @t2_dup(%Slot %v12)
  call void @t2_drop_array(%Array* %v9)
  call void @t2_drop(%Slot %v8)
  br label %join11
else2:
  %v16 = call %Slot @t2_stringify(%Slot %a1)
  %v17 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_Impl_SIG_12, i64 0, i64 0), i64 8)
  %v18 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_12.box to i64))
  %v19 = call i64 @t2_strcmp_s(%Slot %v16, %Slot %v18)
  %v20 = add i64 0, 0
  %v21 = icmp eq i64 %v19, %v20
  %v22 = call %Slot @t2_box_bool(i1 %v21)
  %v23 = call i1 @t2_truth_slot(%Slot %v22)
  br i1 %v23, label %then3, label %else4
then3:
  br label %join5
else4:
  call void @t2_drop(%Slot %v22)
  %v25 = call %Str @t2_str(i8* getelementptr ([8 x i8], [8 x i8]* @si_Chalk_Impl_SIG_13, i64 0, i64 0), i64 7)
  %v26 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_13.box to i64))
  %v27 = call i64 @t2_strcmp_s(%Slot %v16, %Slot %v26)
  %v28 = add i64 0, 0
  %v29 = icmp eq i64 %v27, %v28
  %v30 = call %Slot @t2_box_bool(i1 %v29)
  br label %join5
join5:
  %v31 = phi %Slot [ %v22, %then3 ], [ %v30, %else4 ]
  %v32 = call i1 @t2_truth_slot(%Slot %v31)
  call void @t2_drop(%Slot %v31)
  br i1 %v32, label %then6, label %else7
then6:
  call void @t2_drop(%Slot %v16)
  %v35 = add i1 0, 0
  %v36 = call %Slot @t2_box_bool(i1 %v35)
  %v37 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v37, %Slot %v36)
  %v39 = call %Slot @t2_aref(%Array* %v37)
  %v40 = select i1 %v0, %Slot %v39, %Slot %v36
  call void @t2_dup(%Slot %v40)
  call void @t2_drop_array(%Array* %v37)
  call void @t2_drop(%Slot %v36)
  br label %join10
else7:
  %v44 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_SIG_14, i64 0, i64 0), i64 24)
  %v45 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_14.box to i64))
  %v46 = call %Slot @t2_concat_s(%Slot %v45, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v48 = call %Slot @t2_stringify(%Slot %v46)
  call void @t2_drop(%Slot %v46)
  %v50 = call %Str @t2_str(i8* getelementptr ([51 x i8], [51 x i8]* @si_Chalk_Impl_SIG_15, i64 0, i64 0), i64 50)
  %v51 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_15.box to i64))
  %v52 = call %Slot @t2_concat_s(%Slot %v48, %Slot %v51)
  call void @t2_drop(%Slot %v48)
  %v54 = call %Slot @fi_Chalk_Impl_SIG_refuse(%Slot %v52)
  call void @t2_drop(%Slot %v52)
  %v56 = load i1, i1* @t2_dying
  br i1 %v56, label %unwind8, label %cont9
unwind8:
  call void @t2_drop(%Slot %v54)
  %v58 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v58)
  ret %Slot %v58
cont9:
  %v60 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v60, %Slot %v54)
  %v62 = call %Slot @t2_aref(%Array* %v60)
  %v63 = select i1 %v0, %Slot %v62, %Slot %v54
  call void @t2_dup(%Slot %v63)
  call void @t2_drop_array(%Array* %v60)
  call void @t2_drop(%Slot %v54)
  br label %join10
join10:
  %v67 = phi %Slot [ %v40, %then6 ], [ %v63, %cont9 ]
  br label %join11
join11:
  %v68 = phi %Slot [ %v12, %then1 ], [ %v67, %join10 ]
  ret %Slot %v68
}

define internal %Slot @fi_Chalk_Impl_SIG_EXISTS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_SIG_10, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_SIG_1, i64 0, i64 0), i64 16)
  %so.m = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_SIG_11, i64 0, i64 0), i64 6)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_SIG_EXISTS(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_SIG_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_9, i64 0, i64 0), i64 26)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call %Str @t2_slot_key(%Slot %a1)
  %v5 = call %Slot @t2_hget(%Slot %v3, %Str %v4)
  call void @t2_dup(%Slot %v5)
  call void @t2_drop_str(%Str %v4)
  ret %Slot %v5
}

define internal %Slot @fi_Chalk_Impl_SIG_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_SIG_16, i64 0, i64 0), i64 23)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_SIG_1, i64 0, i64 0), i64 16)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_SIG_17, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_SIG_FETCH(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_SIG_FIRSTKEY(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([59 x i8], [59 x i8]* @si_Chalk_Impl_SIG_19, i64 0, i64 0), i64 58)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_19.box to i64))
  %v4 = call %Slot @fi_Chalk_Impl_SIG_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v4)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
cont2:
  ret %Slot %v4
}

define internal %Slot @fi_Chalk_Impl_SIG_FIRSTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %so.c = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_SIG_1, i64 0, i64 0), i64 16)
  %so.m = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_Impl_SIG_18, i64 0, i64 0), i64 8)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_SIG_FIRSTKEY(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_SIG_NEXTKEY(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([59 x i8], [59 x i8]* @si_Chalk_Impl_SIG_19, i64 0, i64 0), i64 58)
  %v3 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_19.box to i64))
  %v4 = call %Slot @fi_Chalk_Impl_SIG_refuse(%Slot %v3)
  %v5 = load i1, i1* @t2_dying
  br i1 %v5, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v4)
  %v7 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v7)
  ret %Slot %v7
cont2:
  ret %Slot %v4
}

define internal %Slot @fi_Chalk_Impl_SIG_NEXTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_Impl_SIG_20, i64 0, i64 0), i64 25)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_SIG_1, i64 0, i64 0), i64 16)
  %so.m = call %Str @t2_str(i8* getelementptr ([8 x i8], [8 x i8]* @si_Chalk_Impl_SIG_21, i64 0, i64 0), i64 7)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_SIG_NEXTKEY(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_SIG_STORE(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_slot_key(%Slot %a1)
  %v3 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_9, i64 0, i64 0), i64 26)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  call void @t2_dup(%Slot %v4)
  call void @t2_hset(%Slot %v4, %Str %v2, %Slot %a2)
  call void @t2_drop(%Slot %v4)
  call void @t2_drop_str(%Str %v2)
  %v9 = call %Array* @t2_new_array()
  %v10 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v9, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v13 = call %Slot @t2_aref(%Array* %v9)
  %v14 = call %Slot @t2_slot(i8 0, i64 0)
  %v15 = select i1 %v0, %Slot %v13, %Slot %v14
  call void @t2_dup(%Slot %v15)
  call void @t2_drop_array(%Array* %v9)
  ret %Slot %v15
}

define internal %Slot @fi_Chalk_Impl_SIG_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 2, i64 2, i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_Impl_SIG_22, i64 0, i64 0), i64 23)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_SIG_1, i64 0, i64 0), i64 16)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_SIG_23, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  call void @t2_dup(%Slot %a2)
  %r = call %Slot @fi_Chalk_Impl_SIG_STORE(%Slot %a0, %Slot %a1, %Slot %a2)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  call void @t2_drop(%Slot %a2)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_SIG___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3) {
entry0:
  %v0.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v3, %Slot %a0)
  call void @t2_apush(%Array* %v3, %Slot %a1)
  call void @t2_apush(%Array* %v3, %Slot %a2)
  call void @t2_apush(%Array* %v3, %Slot %a3)
  %v8 = add i64 0, 0
  %v9 = call %Slot @t2_aget(%Array* %v3, i64 %v8)
  call void @t2_dup(%Slot %v9)
  call void @t2_cell_set(%Slot* %v0, %Slot %v9)
  %v12 = add i64 0, 1
  %v13 = call %Slot @t2_aget(%Array* %v3, i64 %v12)
  call void @t2_dup(%Slot %v13)
  call void @t2_drop(%Slot %v13)
  %v16 = add i64 0, 2
  %v17 = call %Slot @t2_aget(%Array* %v3, i64 %v16)
  call void @t2_dup(%Slot %v17)
  call void @t2_drop(%Slot %v17)
  %v20 = add i64 0, 3
  %v21 = call %Slot @t2_aget(%Array* %v3, i64 %v20)
  call void @t2_dup(%Slot %v21)
  call void @t2_drop_array(%Array* %v3)
  call void @t2_drop(%Slot %v21)
  %v25 = call %Slot @t2_hnew()
  %v26 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_SIG_9, i64 0, i64 0), i64 26)
  call void @t2_hset(%Slot %v9, %Str %v26, %Slot %v25)
  call void @t2_drop(%Slot %v9)
  call void @t2_drop(%Slot %v25)
  %v30 = call %Array* @t2_new_array()
  %v31 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v30, %Array* %v31)
  call void @t2_drop_array(%Array* %v31)
  %v34 = call %Slot @t2_aref(%Array* %v30)
  %v35 = call %Slot @t2_slot(i8 0, i64 0)
  %v36 = select i1 %v1, %Slot %v34, %Slot %v35
  call void @t2_dup(%Slot %v36)
  call void @t2_drop_array(%Array* %v30)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v36
}

define internal %Slot @fi_Chalk_Impl_SIG___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  call void @t2_dup(%Slot %a2)
  %a3 = call %Slot @t2_aget(%Array* %args, i64 3)
  call void @t2_dup(%Slot %a3)
  %r = call %Slot @fi_Chalk_Impl_SIG___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  call void @t2_drop(%Slot %a2)
  call void @t2_drop(%Slot %a3)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_SIG_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_Impl_SIG_1, i64 0, i64 0), i64 16)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  %v30 = add i64 0, 2
  %v31 = call %Slot @t2_aget(%Array* %v23, i64 %v30)
  call void @t2_dup(%Slot %v31)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v31)
  %v35 = load %Slot, %Slot* %v2
  %v36 = add i1 0, 0
  %v37 = add i1 0, 1
  store i1 %v36, i1* @t2_want
  store i1 %v37, i1* @t2_void
  %v39 = call %Slot @fi_Chalk_Impl_SIG___INITFIELDS(%Slot %v35, %Slot %v11, %Slot %v27, %Slot %v31)
  call void @t2_drop(%Slot %v27)
  call void @t2_drop(%Slot %v31)
  call void @t2_drop(%Slot %v39)
  %v43 = load i1, i1* @t2_dying
  br i1 %v43, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v45 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v45)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v45
cont2:
  %v50 = call i64 @t2_hcount(%Slot %v11)
  %v51 = call i1 @t2_truth_i64(i64 %v50)
  br i1 %v51, label %then3, label %else5
then3:
  %v52 = call %Str @t2_str(i8* getelementptr ([61 x i8], [61 x i8]* @si_Chalk_Impl_SIG_24, i64 0, i64 0), i64 60)
  %v53 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v55 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_SIG_25, i64 0, i64 0), i64 2)
  %v56 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_25.box to i64))
  %v57 = call %Slot @t2_join_s(%Slot %v56, %Array* %v53)
  call void @t2_drop_array(%Array* %v53)
  %v59 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_24.box to i64))
  %v60 = call %Slot @t2_concat_s(%Slot %v59, %Slot %v57)
  call void @t2_drop(%Slot %v57)
  %v62 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_SIG_26, i64 0, i64 0), i64 4)
  %v63 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_26.box to i64))
  %v64 = call %Slot @t2_concat_s(%Slot %v60, %Slot %v63)
  call void @t2_drop(%Slot %v60)
  %v66 = load %Slot, %Slot* %v1
  %v67 = call %Slot @t2_stringify(%Slot %v66)
  %v68 = call %Slot @t2_concat_s(%Slot %v64, %Slot %v67)
  call void @t2_drop(%Slot %v64)
  call void @t2_drop(%Slot %v67)
  %v71 = call %Slot @t2_stringify(%Slot %v68)
  call void @t2_drop(%Slot %v68)
  %v73 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_SIG_27, i64 0, i64 0), i64 6)
  %v74 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_27.box to i64))
  %v75 = call %Slot @t2_concat_s(%Slot %v71, %Slot %v74)
  call void @t2_drop(%Slot %v71)
  %v77 = call %Slot @t2_stringify(%Slot %v75)
  call void @t2_drop(%Slot %v75)
  %v79 = load %Slot, %Slot* %v0
  %v80 = call %Slot @t2_stringify(%Slot %v79)
  %v81 = call %Slot @t2_concat_s(%Slot %v77, %Slot %v80)
  call void @t2_drop(%Slot %v77)
  call void @t2_drop(%Slot %v80)
  %v84 = call %Slot @t2_stringify(%Slot %v81)
  call void @t2_drop(%Slot %v81)
  %v86 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_SIG_28, i64 0, i64 0), i64 2)
  %v87 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_28.box to i64))
  %v88 = call %Slot @t2_concat_s(%Slot %v84, %Slot %v87)
  call void @t2_drop(%Slot %v84)
  %v90 = call %Str @t2_str(i8* getelementptr ([35 x i8], [35 x i8]* @si_Chalk_Impl_SIG_29, i64 0, i64 0), i64 34)
  %v91 = call %Slot @t2_die_value(%Slot %v88, %Str %v90)
  call void @t2_drop(%Slot %v88)
  call void @t2_die_unwind_slot(%Slot %v91)
  call void @t2_drop(%Slot %v91)
  %v95 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v95)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v95
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v101 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v101)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v101
}

define internal %Slot @fi_Chalk_Impl_SIG_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_SIG_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_SIG_refuse(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_Impl_SIG_4, i64 0, i64 0), i64 28)
  %v3 = call %Slot @t2_stringify(%Slot %a0)
  %v4 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_4.box to i64))
  %v5 = call %Slot @t2_concat_s(%Slot %v4, %Slot %v3)
  call void @t2_drop(%Slot %v3)
  %v7 = call %Slot @t2_stringify(%Slot %v5)
  call void @t2_drop(%Slot %v5)
  %v9 = call %Str @t2_str(i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_Impl_SIG_5, i64 0, i64 0), i64 1)
  %v10 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_SIG_5.box to i64))
  %v11 = call %Slot @t2_concat_s(%Slot %v7, %Slot %v10)
  call void @t2_drop(%Slot %v7)
  %v13 = call %Slot @t2_stringify(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v15 = call %Str @t2_slot_str_own(%Slot %v13)
  call void @t2_drop(%Slot %v13)
  call void @t2_eprint(%Str %v15)
  call void @t2_drop_str(%Str %v15)
  %v19 = add i64 0, 1
  %v20 = add i64 0, 255
  call void @t2_exit_sub(i64 %v20)
  unreachable
dead1:
  unreachable
}

define internal %Slot @fi_Chalk_Impl_SIG_refuse_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 0, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_Impl_SIG_3, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_SIG_refuse(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::Impl::Scalar
@si_Chalk_Impl_Scalar_1 = private unnamed_addr constant [20 x i8] c"Chalk::Impl::Scalar\00"
@si_Chalk_Impl_Scalar_2 = private unnamed_addr constant [6 x i8] c"FETCH\00"
@si_Chalk_Impl_Scalar_3 = private unnamed_addr constant [28 x i8] c"Chalk::Impl::Scalar::$value\00"
@si_Chalk_Impl_Scalar_4 = private unnamed_addr constant [27 x i8] c"Chalk::Impl::Scalar::STORE\00"
@si_Chalk_Impl_Scalar_5 = private unnamed_addr constant [6 x i8] c"STORE\00"
@si_Chalk_Impl_Scalar_6 = private unnamed_addr constant [64 x i8] c"Unrecognized parameters for \22Chalk::Impl::Scalar\22 constructor: \00"
@si_Chalk_Impl_Scalar_6.box = private constant %Str { i8* getelementptr ([64 x i8], [64 x i8]* @si_Chalk_Impl_Scalar_6, i64 0, i64 0), i64 63, i8 0 }
@si_Chalk_Impl_Scalar_7 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_Impl_Scalar_7.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Scalar_7, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_Scalar_8 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_Impl_Scalar_8.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_Scalar_8, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_Impl_Scalar_9 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_Impl_Scalar_9.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_Scalar_9, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_Impl_Scalar_10 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_Impl_Scalar_10.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Scalar_10, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_Impl_Scalar_11 = private unnamed_addr constant [38 x i8] c" at Chalk::Impl::Scalar::new line 6.\0A\00"
define internal %Slot @fi_Chalk_Impl_Scalar_FETCH(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Scalar_3, i64 0, i64 0), i64 27)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  call void @t2_dup(%Slot %v3)
  ret %Slot %v3
}

define internal %Slot @fi_Chalk_Impl_Scalar_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %so.c = call %Str @t2_str(i8* getelementptr ([20 x i8], [20 x i8]* @si_Chalk_Impl_Scalar_1, i64 0, i64 0), i64 19)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_Scalar_2, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_Impl_Scalar_FETCH(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_Impl_Scalar_STORE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Scalar_3, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %a0, %Str %v2, %Slot %a1)
  %v4 = call %Array* @t2_new_array()
  %v5 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v4, %Array* %v5)
  call void @t2_drop_array(%Array* %v5)
  %v8 = call %Slot @t2_aref(%Array* %v4)
  %v9 = call %Slot @t2_slot(i8 0, i64 0)
  %v10 = select i1 %v0, %Slot %v8, %Slot %v9
  call void @t2_dup(%Slot %v10)
  call void @t2_drop_array(%Array* %v4)
  ret %Slot %v10
}

define internal %Slot @fi_Chalk_Impl_Scalar_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_Impl_Scalar_4, i64 0, i64 0), i64 26)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([20 x i8], [20 x i8]* @si_Chalk_Impl_Scalar_1, i64 0, i64 0), i64 19)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_Impl_Scalar_5, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_Impl_Scalar_STORE(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_Scalar___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3) {
entry0:
  %v0.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v3, %Slot %a0)
  call void @t2_apush(%Array* %v3, %Slot %a1)
  call void @t2_apush(%Array* %v3, %Slot %a2)
  call void @t2_apush(%Array* %v3, %Slot %a3)
  %v8 = add i64 0, 0
  %v9 = call %Slot @t2_aget(%Array* %v3, i64 %v8)
  call void @t2_dup(%Slot %v9)
  call void @t2_cell_set(%Slot* %v0, %Slot %v9)
  %v12 = add i64 0, 1
  %v13 = call %Slot @t2_aget(%Array* %v3, i64 %v12)
  call void @t2_dup(%Slot %v13)
  call void @t2_drop(%Slot %v13)
  %v16 = add i64 0, 2
  %v17 = call %Slot @t2_aget(%Array* %v3, i64 %v16)
  call void @t2_dup(%Slot %v17)
  call void @t2_drop(%Slot %v17)
  %v20 = add i64 0, 3
  %v21 = call %Slot @t2_aget(%Array* %v3, i64 %v20)
  call void @t2_dup(%Slot %v21)
  call void @t2_drop_array(%Array* %v3)
  call void @t2_drop(%Slot %v21)
  %v25 = call %Slot @t2_slot(i8 0, i64 0)
  %v26 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_Impl_Scalar_3, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v9, %Str %v26, %Slot %v25)
  call void @t2_drop(%Slot %v9)
  %v29 = call %Array* @t2_new_array()
  %v30 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v29, %Array* %v30)
  call void @t2_drop_array(%Array* %v30)
  %v33 = call %Slot @t2_aref(%Array* %v29)
  %v34 = select i1 %v1, %Slot %v33, %Slot %v25
  call void @t2_dup(%Slot %v34)
  call void @t2_drop_array(%Array* %v29)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v34
}

define internal %Slot @fi_Chalk_Impl_Scalar___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  call void @t2_dup(%Slot %a2)
  %a3 = call %Slot @t2_aget(%Array* %args, i64 3)
  call void @t2_dup(%Slot %a3)
  %r = call %Slot @fi_Chalk_Impl_Scalar___INITFIELDS(%Slot %a0, %Slot %a1, %Slot %a2, %Slot %a3)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  call void @t2_drop(%Slot %a2)
  call void @t2_drop(%Slot %a3)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_Impl_Scalar_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([20 x i8], [20 x i8]* @si_Chalk_Impl_Scalar_1, i64 0, i64 0), i64 19)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  %v30 = add i64 0, 2
  %v31 = call %Slot @t2_aget(%Array* %v23, i64 %v30)
  call void @t2_dup(%Slot %v31)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v31)
  %v35 = load %Slot, %Slot* %v2
  %v36 = add i1 0, 0
  %v37 = add i1 0, 1
  store i1 %v36, i1* @t2_want
  store i1 %v37, i1* @t2_void
  %v39 = call %Slot @fi_Chalk_Impl_Scalar___INITFIELDS(%Slot %v35, %Slot %v11, %Slot %v27, %Slot %v31)
  call void @t2_drop(%Slot %v27)
  call void @t2_drop(%Slot %v31)
  call void @t2_drop(%Slot %v39)
  %v43 = load i1, i1* @t2_dying
  br i1 %v43, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v45 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v45)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v45
cont2:
  %v50 = call i64 @t2_hcount(%Slot %v11)
  %v51 = call i1 @t2_truth_i64(i64 %v50)
  br i1 %v51, label %then3, label %else5
then3:
  %v52 = call %Str @t2_str(i8* getelementptr ([64 x i8], [64 x i8]* @si_Chalk_Impl_Scalar_6, i64 0, i64 0), i64 63)
  %v53 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v55 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Scalar_7, i64 0, i64 0), i64 2)
  %v56 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Scalar_7.box to i64))
  %v57 = call %Slot @t2_join_s(%Slot %v56, %Array* %v53)
  call void @t2_drop_array(%Array* %v53)
  %v59 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Scalar_6.box to i64))
  %v60 = call %Slot @t2_concat_s(%Slot %v59, %Slot %v57)
  call void @t2_drop(%Slot %v57)
  %v62 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_Impl_Scalar_8, i64 0, i64 0), i64 4)
  %v63 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Scalar_8.box to i64))
  %v64 = call %Slot @t2_concat_s(%Slot %v60, %Slot %v63)
  call void @t2_drop(%Slot %v60)
  %v66 = load %Slot, %Slot* %v1
  %v67 = call %Slot @t2_stringify(%Slot %v66)
  %v68 = call %Slot @t2_concat_s(%Slot %v64, %Slot %v67)
  call void @t2_drop(%Slot %v64)
  call void @t2_drop(%Slot %v67)
  %v71 = call %Slot @t2_stringify(%Slot %v68)
  call void @t2_drop(%Slot %v68)
  %v73 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_Impl_Scalar_9, i64 0, i64 0), i64 6)
  %v74 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Scalar_9.box to i64))
  %v75 = call %Slot @t2_concat_s(%Slot %v71, %Slot %v74)
  call void @t2_drop(%Slot %v71)
  %v77 = call %Slot @t2_stringify(%Slot %v75)
  call void @t2_drop(%Slot %v75)
  %v79 = load %Slot, %Slot* %v0
  %v80 = call %Slot @t2_stringify(%Slot %v79)
  %v81 = call %Slot @t2_concat_s(%Slot %v77, %Slot %v80)
  call void @t2_drop(%Slot %v77)
  call void @t2_drop(%Slot %v80)
  %v84 = call %Slot @t2_stringify(%Slot %v81)
  call void @t2_drop(%Slot %v81)
  %v86 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_Impl_Scalar_10, i64 0, i64 0), i64 2)
  %v87 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_Impl_Scalar_10.box to i64))
  %v88 = call %Slot @t2_concat_s(%Slot %v84, %Slot %v87)
  call void @t2_drop(%Slot %v84)
  %v90 = call %Str @t2_str(i8* getelementptr ([38 x i8], [38 x i8]* @si_Chalk_Impl_Scalar_11, i64 0, i64 0), i64 37)
  %v91 = call %Slot @t2_die_value(%Slot %v88, %Str %v90)
  call void @t2_drop(%Slot %v88)
  call void @t2_die_unwind_slot(%Slot %v91)
  call void @t2_drop(%Slot %v91)
  %v95 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v95)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v95
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v101 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v101)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v101
}

define internal %Slot @fi_Chalk_Impl_Scalar_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_Impl_Scalar_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}


; chalk runtime: Chalk::MOP::Class
@si_Chalk_MOP_Class_1 = private unnamed_addr constant [18 x i8] c"Chalk::MOP::Class\00"
@si_Chalk_MOP_Class_2 = private unnamed_addr constant [6 x i8] c"CLEAR\00"
@si_Chalk_MOP_Class_3 = private unnamed_addr constant [27 x i8] c"Chalk::MOP::Class::_refuse\00"
@si_Chalk_MOP_Class_4 = private unnamed_addr constant [29 x i8] c"chalk: refused at run time: \00"
@si_Chalk_MOP_Class_4.box = private constant %Str { i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_4, i64 0, i64 0), i64 28, i8 0 }
@si_Chalk_MOP_Class_5 = private unnamed_addr constant [2 x i8] c"\0A\00"
@si_Chalk_MOP_Class_5.box = private constant %Str { i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 1, i8 0 }
@si_Chalk_MOP_Class_6 = private unnamed_addr constant [11 x i8] c"the stash \00"
@si_Chalk_MOP_Class_6.box = private constant %Str { i8* getelementptr ([11 x i8], [11 x i8]* @si_Chalk_MOP_Class_6, i64 0, i64 0), i64 10, i8 0 }
@si_Chalk_MOP_Class_7 = private unnamed_addr constant [25 x i8] c"Chalk::MOP::Class::$name\00"
@si_Chalk_MOP_Class_8 = private unnamed_addr constant [63 x i8] c":: emptied or assigned whole (a change to the MOP at run time)\00"
@si_Chalk_MOP_Class_8.box = private constant %Str { i8* getelementptr ([63 x i8], [63 x i8]* @si_Chalk_MOP_Class_8, i64 0, i64 0), i64 62, i8 0 }
@si_Chalk_MOP_Class_9 = private unnamed_addr constant [26 x i8] c"Chalk::MOP::Class::DELETE\00"
@si_Chalk_MOP_Class_10 = private unnamed_addr constant [7 x i8] c"DELETE\00"
@si_Chalk_MOP_Class_11 = private unnamed_addr constant [25 x i8] c"a delete from the stash \00"
@si_Chalk_MOP_Class_11.box = private constant %Str { i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_11, i64 0, i64 0), i64 24, i8 0 }
@si_Chalk_MOP_Class_12 = private unnamed_addr constant [37 x i8] c":: (a change to the MOP at run time)\00"
@si_Chalk_MOP_Class_12.box = private constant %Str { i8* getelementptr ([37 x i8], [37 x i8]* @si_Chalk_MOP_Class_12, i64 0, i64 0), i64 36, i8 0 }
@si_Chalk_MOP_Class_13 = private unnamed_addr constant [26 x i8] c"Chalk::MOP::Class::EXISTS\00"
@si_Chalk_MOP_Class_14 = private unnamed_addr constant [7 x i8] c"EXISTS\00"
@si_Chalk_MOP_Class_15 = private unnamed_addr constant [30 x i8] c"Chalk::MOP::Class::has_symbol\00"
@si_Chalk_MOP_Class_16 = private unnamed_addr constant [11 x i8] c"has_symbol\00"
@si_Chalk_MOP_Class_17 = private unnamed_addr constant [28 x i8] c"Chalk::MOP::Class::$symbols\00"
@si_Chalk_MOP_Class_18 = private unnamed_addr constant [36 x i8] c"Chalk::MOP::Class::$symbols_unknown\00"
@si_Chalk_MOP_Class_19 = private unnamed_addr constant [9 x i8] c"whether \00"
@si_Chalk_MOP_Class_19.box = private constant %Str { i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_MOP_Class_19, i64 0, i64 0), i64 8, i8 0 }
@si_Chalk_MOP_Class_20 = private unnamed_addr constant [10 x i8] c":: holds \00"
@si_Chalk_MOP_Class_20.box = private constant %Str { i8* getelementptr ([10 x i8], [10 x i8]* @si_Chalk_MOP_Class_20, i64 0, i64 0), i64 9, i8 0 }
@si_Chalk_MOP_Class_21 = private unnamed_addr constant [82 x i8] c" (its presence is not known: the toolchain made it, or no symbol table was given)\00"
@si_Chalk_MOP_Class_21.box = private constant %Str { i8* getelementptr ([82 x i8], [82 x i8]* @si_Chalk_MOP_Class_21, i64 0, i64 0), i64 81, i8 0 }
@si_Chalk_MOP_Class_22 = private unnamed_addr constant [25 x i8] c"Chalk::MOP::Class::FETCH\00"
@si_Chalk_MOP_Class_23 = private unnamed_addr constant [6 x i8] c"FETCH\00"
@si_Chalk_MOP_Class_24 = private unnamed_addr constant [9 x i8] c"FIRSTKEY\00"
@si_Chalk_MOP_Class_25 = private unnamed_addr constant [23 x i8] c"the keys of the stash \00"
@si_Chalk_MOP_Class_25.box = private constant %Str { i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_MOP_Class_25, i64 0, i64 0), i64 22, i8 0 }
@si_Chalk_MOP_Class_26 = private unnamed_addr constant [46 x i8] c":: (perl's own names in it are not all known)\00"
@si_Chalk_MOP_Class_26.box = private constant %Str { i8* getelementptr ([46 x i8], [46 x i8]* @si_Chalk_MOP_Class_26, i64 0, i64 0), i64 45, i8 0 }
@si_Chalk_MOP_Class_27 = private unnamed_addr constant [27 x i8] c"Chalk::MOP::Class::NEXTKEY\00"
@si_Chalk_MOP_Class_28 = private unnamed_addr constant [8 x i8] c"NEXTKEY\00"
@si_Chalk_MOP_Class_29 = private unnamed_addr constant [25 x i8] c"Chalk::MOP::Class::STORE\00"
@si_Chalk_MOP_Class_30 = private unnamed_addr constant [6 x i8] c"STORE\00"
@si_Chalk_MOP_Class_31 = private unnamed_addr constant [24 x i8] c"a store into the stash \00"
@si_Chalk_MOP_Class_31.box = private constant %Str { i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_MOP_Class_31, i64 0, i64 0), i64 23, i8 0 }
@si_Chalk_MOP_Class_32 = private unnamed_addr constant [35 x i8] c"Chalk::MOP::Class::declare_symbols\00"
@si_Chalk_MOP_Class_33 = private unnamed_addr constant [16 x i8] c"declare_symbols\00"
@si_Chalk_MOP_Class_33.box = private constant %Str { i8* getelementptr ([16 x i8], [16 x i8]* @si_Chalk_MOP_Class_33, i64 0, i64 0), i64 15, i8 0 }
@si_Chalk_MOP_Class_34 = private unnamed_addr constant [36 x i8] c"Chalk::MOP::Class::_assert_unsealed\00"
@si_Chalk_MOP_Class_35 = private unnamed_addr constant [17 x i8] c"_assert_unsealed\00"
@si_Chalk_MOP_Class_36 = private unnamed_addr constant [27 x i8] c"Chalk::MOP::Class::$sealed\00"
@si_Chalk_MOP_Class_37 = private unnamed_addr constant [20 x i8] c"Chalk::MOP::Class: \00"
@si_Chalk_MOP_Class_37.box = private constant %Str { i8* getelementptr ([20 x i8], [20 x i8]* @si_Chalk_MOP_Class_37, i64 0, i64 0), i64 19, i8 0 }
@si_Chalk_MOP_Class_38 = private unnamed_addr constant [19 x i8] c" on sealed class '\00"
@si_Chalk_MOP_Class_38.box = private constant %Str { i8* getelementptr ([19 x i8], [19 x i8]* @si_Chalk_MOP_Class_38, i64 0, i64 0), i64 18, i8 0 }
@si_Chalk_MOP_Class_39 = private unnamed_addr constant [6 x i8] c"' -- \00"
@si_Chalk_MOP_Class_39.box = private constant %Str { i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_MOP_Class_39, i64 0, i64 0), i64 5, i8 0 }
@si_Chalk_MOP_Class_40 = private unnamed_addr constant [29 x i8] c"construction ended at seal()\00"
@si_Chalk_MOP_Class_40.box = private constant %Str { i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_40, i64 0, i64 0), i64 28, i8 0 }
@si_Chalk_MOP_Class_41 = private unnamed_addr constant [37 x i8] c" at lib/Chalk/MOP/Class.pm line 44.\0A\00"
@si_Chalk_MOP_Class_42 = private unnamed_addr constant [5 x i8] c"name\00"
@si_Chalk_MOP_Class_43 = private unnamed_addr constant [77 x i8] c"Required parameter 'name' is missing for \22Chalk::MOP::Class\22 constructor at \00"
@si_Chalk_MOP_Class_43.box = private constant %Str { i8* getelementptr ([77 x i8], [77 x i8]* @si_Chalk_MOP_Class_43, i64 0, i64 0), i64 76, i8 0 }
@si_Chalk_MOP_Class_44 = private unnamed_addr constant [7 x i8] c" line \00"
@si_Chalk_MOP_Class_44.box = private constant %Str { i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_MOP_Class_44, i64 0, i64 0), i64 6, i8 0 }
@si_Chalk_MOP_Class_45 = private unnamed_addr constant [3 x i8] c".\0A\00"
@si_Chalk_MOP_Class_45.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_45, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_MOP_Class_46 = private unnamed_addr constant [45 x i8] c" at Chalk::MOP::Class::__INITFIELDS line 3.\0A\00"
@si_Chalk_MOP_Class_47 = private unnamed_addr constant [11 x i8] c"superclass\00"
@si_Chalk_MOP_Class_48 = private unnamed_addr constant [31 x i8] c"Chalk::MOP::Class::$superclass\00"
@si_Chalk_MOP_Class_49 = private unnamed_addr constant [12 x i8] c"parent_name\00"
@si_Chalk_MOP_Class_50 = private unnamed_addr constant [32 x i8] c"Chalk::MOP::Class::$parent_name\00"
@si_Chalk_MOP_Class_51 = private unnamed_addr constant [8 x i8] c"parents\00"
@si_Chalk_MOP_Class_52 = private unnamed_addr constant [28 x i8] c"Chalk::MOP::Class::$parents\00"
@si_Chalk_MOP_Class_53 = private unnamed_addr constant [4 x i8] c"mop\00"
@si_Chalk_MOP_Class_54 = private unnamed_addr constant [76 x i8] c"Required parameter 'mop' is missing for \22Chalk::MOP::Class\22 constructor at \00"
@si_Chalk_MOP_Class_54.box = private constant %Str { i8* getelementptr ([76 x i8], [76 x i8]* @si_Chalk_MOP_Class_54, i64 0, i64 0), i64 75, i8 0 }
@si_Chalk_MOP_Class_55 = private unnamed_addr constant [45 x i8] c" at Chalk::MOP::Class::__INITFIELDS line 8.\0A\00"
@si_Chalk_MOP_Class_56 = private unnamed_addr constant [24 x i8] c"Chalk::MOP::Class::$mop\00"
@si_Chalk_MOP_Class_57 = private unnamed_addr constant [9 x i8] c"is_class\00"
@si_Chalk_MOP_Class_58 = private unnamed_addr constant [29 x i8] c"Chalk::MOP::Class::$is_class\00"
@si_Chalk_MOP_Class_59 = private unnamed_addr constant [27 x i8] c"Chalk::MOP::Class::@fields\00"
@si_Chalk_MOP_Class_60 = private unnamed_addr constant [28 x i8] c"Chalk::MOP::Class::@methods\00"
@si_Chalk_MOP_Class_61 = private unnamed_addr constant [25 x i8] c"Chalk::MOP::Class::@subs\00"
@si_Chalk_MOP_Class_62 = private unnamed_addr constant [28 x i8] c"Chalk::MOP::Class::@imports\00"
@si_Chalk_MOP_Class_63 = private unnamed_addr constant [34 x i8] c"Chalk::MOP::Class::@adjust_blocks\00"
@si_Chalk_MOP_Class_64 = private unnamed_addr constant [37 x i8] c"Chalk::MOP::Class::@class_scope_vars\00"
@si_Chalk_MOP_Class_65 = private unnamed_addr constant [31 x i8] c"Chalk::MOP::Class::@statements\00"
@si_Chalk_MOP_Class_66 = private unnamed_addr constant [34 x i8] c"Chalk::MOP::Class::@use_constants\00"
@si_Chalk_MOP_Class_67 = private unnamed_addr constant [29 x i8] c"Chalk::MOP::Class::@unloaded\00"
@si_Chalk_MOP_Class_68 = private unnamed_addr constant [30 x i8] c"Chalk::MOP::Class::%overloads\00"
@si_Chalk_MOP_Class_69 = private unnamed_addr constant [38 x i8] c"Chalk::MOP::Class::$overload_fallback\00"
@si_Chalk_MOP_Class_70 = private unnamed_addr constant [32 x i8] c"Chalk::MOP::Class::$constructor\00"
@si_Chalk_MOP_Class_71 = private unnamed_addr constant [32 x i8] c"Chalk::MOP::Class::$field_setup\00"
@si_Chalk_MOP_Class_72 = private unnamed_addr constant [62 x i8] c"Unrecognized parameters for \22Chalk::MOP::Class\22 constructor: \00"
@si_Chalk_MOP_Class_72.box = private constant %Str { i8* getelementptr ([62 x i8], [62 x i8]* @si_Chalk_MOP_Class_72, i64 0, i64 0), i64 61, i8 0 }
@si_Chalk_MOP_Class_73 = private unnamed_addr constant [3 x i8] c", \00"
@si_Chalk_MOP_Class_73.box = private constant %Str { i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_73, i64 0, i64 0), i64 2, i8 0 }
@si_Chalk_MOP_Class_74 = private unnamed_addr constant [5 x i8] c" at \00"
@si_Chalk_MOP_Class_74.box = private constant %Str { i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_MOP_Class_74, i64 0, i64 0), i64 4, i8 0 }
@si_Chalk_MOP_Class_75 = private unnamed_addr constant [36 x i8] c" at Chalk::MOP::Class::new line 6.\0A\00"
define internal %Slot @fi_Chalk_MOP_Class_CLEAR(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([11 x i8], [11 x i8]* @si_Chalk_MOP_Class_6, i64 0, i64 0), i64 10)
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_7, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  %v5 = call %Slot @t2_stringify(%Slot %v4)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_6.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v6, %Slot %v5)
  call void @t2_drop(%Slot %v5)
  %v9 = call %Slot @t2_stringify(%Slot %v7)
  call void @t2_drop(%Slot %v7)
  %v11 = call %Str @t2_str(i8* getelementptr ([63 x i8], [63 x i8]* @si_Chalk_MOP_Class_8, i64 0, i64 0), i64 62)
  %v12 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_8.box to i64))
  %v13 = call %Slot @t2_concat_s(%Slot %v9, %Slot %v12)
  call void @t2_drop(%Slot %v9)
  %v15 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v13)
  call void @t2_drop(%Slot %v13)
  %v17 = load i1, i1* @t2_dying
  br i1 %v17, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v15)
  %v19 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v19)
  ret %Slot %v19
cont2:
  ret %Slot %v15
}

define internal %Slot @fi_Chalk_MOP_Class_CLEAR_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %so.c = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 17)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_MOP_Class_2, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class_CLEAR(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class_DELETE(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_11, i64 0, i64 0), i64 24)
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_7, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  %v5 = call %Slot @t2_stringify(%Slot %v4)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_11.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v6, %Slot %v5)
  call void @t2_drop(%Slot %v5)
  %v9 = call %Slot @t2_stringify(%Slot %v7)
  call void @t2_drop(%Slot %v7)
  %v11 = call %Str @t2_str(i8* getelementptr ([37 x i8], [37 x i8]* @si_Chalk_MOP_Class_12, i64 0, i64 0), i64 36)
  %v12 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_12.box to i64))
  %v13 = call %Slot @t2_concat_s(%Slot %v9, %Slot %v12)
  call void @t2_drop(%Slot %v9)
  %v15 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v13)
  call void @t2_drop(%Slot %v13)
  %v17 = load i1, i1* @t2_dying
  br i1 %v17, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v15)
  %v19 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v19)
  ret %Slot %v19
cont2:
  ret %Slot %v15
}

define internal %Slot @fi_Chalk_MOP_Class_DELETE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_MOP_Class_9, i64 0, i64 0), i64 25)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 17)
  %so.m = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_MOP_Class_10, i64 0, i64 0), i64 6)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_MOP_Class_DELETE(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class_EXISTS(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $key
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_cell_set(%Slot* %v0, %Slot %a1)
  %v4 = load %Slot, %Slot* %v0
  %v5 = call %Slot @fi_Chalk_MOP_Class_has_symbol(%Slot %a0, %Slot %v4)
  %v6 = load i1, i1* @t2_dying
  br i1 %v6, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v5)
  %v8 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v8)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v8
cont2:
  %v11 = call i1 @t2_defined(%Slot %v5)
  br i1 %v11, label %then3, label %else4
then3:
  %v12 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v12, %Slot %v5)
  %v14 = call %Slot @t2_aref(%Array* %v12)
  %v15 = select i1 %v1, %Slot %v14, %Slot %v5
  call void @t2_dup(%Slot %v15)
  call void @t2_drop_array(%Array* %v12)
  call void @t2_drop(%Slot %v5)
  br label %join7
else4:
  call void @t2_drop(%Slot %v5)
  %v20 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_MOP_Class_19, i64 0, i64 0), i64 8)
  %v21 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_7, i64 0, i64 0), i64 24)
  %v22 = call %Slot @t2_hget(%Slot %a0, %Str %v21)
  %v23 = call %Slot @t2_stringify(%Slot %v22)
  %v24 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_19.box to i64))
  %v25 = call %Slot @t2_concat_s(%Slot %v24, %Slot %v23)
  call void @t2_drop(%Slot %v23)
  %v27 = call %Slot @t2_stringify(%Slot %v25)
  call void @t2_drop(%Slot %v25)
  %v29 = call %Str @t2_str(i8* getelementptr ([10 x i8], [10 x i8]* @si_Chalk_MOP_Class_20, i64 0, i64 0), i64 9)
  %v30 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_20.box to i64))
  %v31 = call %Slot @t2_concat_s(%Slot %v27, %Slot %v30)
  call void @t2_drop(%Slot %v27)
  %v33 = call %Slot @t2_stringify(%Slot %v31)
  call void @t2_drop(%Slot %v31)
  %v35 = load %Slot, %Slot* %v0
  %v36 = call %Slot @t2_stringify(%Slot %v35)
  %v37 = call %Slot @t2_concat_s(%Slot %v33, %Slot %v36)
  call void @t2_drop(%Slot %v33)
  call void @t2_drop(%Slot %v36)
  %v40 = call %Slot @t2_stringify(%Slot %v37)
  call void @t2_drop(%Slot %v37)
  %v42 = call %Str @t2_str(i8* getelementptr ([82 x i8], [82 x i8]* @si_Chalk_MOP_Class_21, i64 0, i64 0), i64 81)
  %v43 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_21.box to i64))
  %v44 = call %Slot @t2_concat_s(%Slot %v40, %Slot %v43)
  call void @t2_drop(%Slot %v40)
  %v46 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v44)
  call void @t2_drop(%Slot %v44)
  %v48 = load i1, i1* @t2_dying
  br i1 %v48, label %unwind5, label %cont6
unwind5:
  call void @t2_drop(%Slot %v46)
  %v50 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v50)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v50
cont6:
  %v53 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v53, %Slot %v46)
  %v55 = call %Slot @t2_aref(%Array* %v53)
  %v56 = select i1 %v1, %Slot %v55, %Slot %v46
  call void @t2_dup(%Slot %v56)
  call void @t2_drop_array(%Array* %v53)
  call void @t2_drop(%Slot %v46)
  br label %join7
join7:
  %v60 = phi %Slot [ %v15, %then3 ], [ %v56, %cont6 ]
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v60
}

define internal %Slot @fi_Chalk_MOP_Class_EXISTS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([26 x i8], [26 x i8]* @si_Chalk_MOP_Class_13, i64 0, i64 0), i64 25)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 17)
  %so.m = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_MOP_Class_14, i64 0, i64 0), i64 6)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_MOP_Class_EXISTS(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_MOP_Class_FETCH(%Slot %a0, %Slot %a1) {
entry0:
  %v0.s = alloca %HScalar  ; my $key
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  call void @t2_cell_set(%Slot* %v0, %Slot %a1)
  %v4 = load %Slot, %Slot* %v0
  %v5 = call %Slot @fi_Chalk_MOP_Class_has_symbol(%Slot %a0, %Slot %v4)
  %v6 = load i1, i1* @t2_dying
  br i1 %v6, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v5)
  %v8 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v8)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v8
cont2:
  %v11 = call i1 @t2_defined(%Slot %v5)
  br i1 %v11, label %then3, label %else7
then3:
  %v12 = call i1 @t2_truth_slot(%Slot %v5)
  call void @t2_drop(%Slot %v5)
  br i1 %v12, label %then4, label %else5
then4:
  %v14 = add i64 0, 1
  %v15 = call %Slot @t2_box_i64(i64 %v14)
  br label %join6
else5:
  %v16 = call %Slot @t2_slot(i8 0, i64 0)
  br label %join6
join6:
  %v17 = phi %Slot [ %v15, %then4 ], [ %v16, %else5 ]
  %v18 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v18, %Slot %v17)
  %v20 = call %Slot @t2_aref(%Array* %v18)
  %v21 = select i1 %v1, %Slot %v20, %Slot %v17
  call void @t2_dup(%Slot %v21)
  call void @t2_drop_array(%Array* %v18)
  br label %join10
else7:
  call void @t2_drop(%Slot %v5)
  %v25 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_MOP_Class_19, i64 0, i64 0), i64 8)
  %v26 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_7, i64 0, i64 0), i64 24)
  %v27 = call %Slot @t2_hget(%Slot %a0, %Str %v26)
  %v28 = call %Slot @t2_stringify(%Slot %v27)
  %v29 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_19.box to i64))
  %v30 = call %Slot @t2_concat_s(%Slot %v29, %Slot %v28)
  call void @t2_drop(%Slot %v28)
  %v32 = call %Slot @t2_stringify(%Slot %v30)
  call void @t2_drop(%Slot %v30)
  %v34 = call %Str @t2_str(i8* getelementptr ([10 x i8], [10 x i8]* @si_Chalk_MOP_Class_20, i64 0, i64 0), i64 9)
  %v35 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_20.box to i64))
  %v36 = call %Slot @t2_concat_s(%Slot %v32, %Slot %v35)
  call void @t2_drop(%Slot %v32)
  %v38 = call %Slot @t2_stringify(%Slot %v36)
  call void @t2_drop(%Slot %v36)
  %v40 = load %Slot, %Slot* %v0
  %v41 = call %Slot @t2_stringify(%Slot %v40)
  %v42 = call %Slot @t2_concat_s(%Slot %v38, %Slot %v41)
  call void @t2_drop(%Slot %v38)
  call void @t2_drop(%Slot %v41)
  %v45 = call %Slot @t2_stringify(%Slot %v42)
  call void @t2_drop(%Slot %v42)
  %v47 = call %Str @t2_str(i8* getelementptr ([82 x i8], [82 x i8]* @si_Chalk_MOP_Class_21, i64 0, i64 0), i64 81)
  %v48 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_21.box to i64))
  %v49 = call %Slot @t2_concat_s(%Slot %v45, %Slot %v48)
  call void @t2_drop(%Slot %v45)
  %v51 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v49)
  call void @t2_drop(%Slot %v49)
  %v53 = load i1, i1* @t2_dying
  br i1 %v53, label %unwind8, label %cont9
unwind8:
  call void @t2_drop(%Slot %v51)
  %v55 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v55)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v55
cont9:
  %v58 = call %Array* @t2_new_array()
  call void @t2_apush(%Array* %v58, %Slot %v51)
  %v60 = call %Slot @t2_aref(%Array* %v58)
  %v61 = select i1 %v1, %Slot %v60, %Slot %v51
  call void @t2_dup(%Slot %v61)
  call void @t2_drop_array(%Array* %v58)
  call void @t2_drop(%Slot %v51)
  br label %join10
join10:
  %v65 = phi %Slot [ %v21, %join6 ], [ %v61, %cont9 ]
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v65
}

define internal %Slot @fi_Chalk_MOP_Class_FETCH_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_22, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 17)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_MOP_Class_23, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_MOP_Class_FETCH(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_MOP_Class_FIRSTKEY(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_MOP_Class_25, i64 0, i64 0), i64 22)
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_7, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  %v5 = call %Slot @t2_stringify(%Slot %v4)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_25.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v6, %Slot %v5)
  call void @t2_drop(%Slot %v5)
  %v9 = call %Slot @t2_stringify(%Slot %v7)
  call void @t2_drop(%Slot %v7)
  %v11 = call %Str @t2_str(i8* getelementptr ([46 x i8], [46 x i8]* @si_Chalk_MOP_Class_26, i64 0, i64 0), i64 45)
  %v12 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_26.box to i64))
  %v13 = call %Slot @t2_concat_s(%Slot %v9, %Slot %v12)
  call void @t2_drop(%Slot %v9)
  %v15 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v13)
  call void @t2_drop(%Slot %v13)
  %v17 = load i1, i1* @t2_dying
  br i1 %v17, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v15)
  %v19 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v19)
  ret %Slot %v19
cont2:
  ret %Slot %v15
}

define internal %Slot @fi_Chalk_MOP_Class_FIRSTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %so.c = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 17)
  %so.m = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_MOP_Class_24, i64 0, i64 0), i64 8)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class_FIRSTKEY(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class_NEXTKEY(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([23 x i8], [23 x i8]* @si_Chalk_MOP_Class_25, i64 0, i64 0), i64 22)
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_7, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  %v5 = call %Slot @t2_stringify(%Slot %v4)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_25.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v6, %Slot %v5)
  call void @t2_drop(%Slot %v5)
  %v9 = call %Slot @t2_stringify(%Slot %v7)
  call void @t2_drop(%Slot %v7)
  %v11 = call %Str @t2_str(i8* getelementptr ([46 x i8], [46 x i8]* @si_Chalk_MOP_Class_26, i64 0, i64 0), i64 45)
  %v12 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_26.box to i64))
  %v13 = call %Slot @t2_concat_s(%Slot %v9, %Slot %v12)
  call void @t2_drop(%Slot %v9)
  %v15 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v13)
  call void @t2_drop(%Slot %v13)
  %v17 = load i1, i1* @t2_dying
  br i1 %v17, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v15)
  %v19 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v19)
  ret %Slot %v19
cont2:
  ret %Slot %v15
}

define internal %Slot @fi_Chalk_MOP_Class_NEXTKEY_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_MOP_Class_27, i64 0, i64 0), i64 26)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 17)
  %so.m = call %Str @t2_str(i8* getelementptr ([8 x i8], [8 x i8]* @si_Chalk_MOP_Class_28, i64 0, i64 0), i64 7)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_MOP_Class_NEXTKEY(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class_STORE(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_MOP_Class_31, i64 0, i64 0), i64 23)
  %v3 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_7, i64 0, i64 0), i64 24)
  %v4 = call %Slot @t2_hget(%Slot %a0, %Str %v3)
  %v5 = call %Slot @t2_stringify(%Slot %v4)
  %v6 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_31.box to i64))
  %v7 = call %Slot @t2_concat_s(%Slot %v6, %Slot %v5)
  call void @t2_drop(%Slot %v5)
  %v9 = call %Slot @t2_stringify(%Slot %v7)
  call void @t2_drop(%Slot %v7)
  %v11 = call %Str @t2_str(i8* getelementptr ([37 x i8], [37 x i8]* @si_Chalk_MOP_Class_12, i64 0, i64 0), i64 36)
  %v12 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_12.box to i64))
  %v13 = call %Slot @t2_concat_s(%Slot %v9, %Slot %v12)
  call void @t2_drop(%Slot %v9)
  %v15 = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %v13)
  call void @t2_drop(%Slot %v13)
  %v17 = load i1, i1* @t2_dying
  br i1 %v17, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v15)
  %v19 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v19)
  ret %Slot %v19
cont2:
  ret %Slot %v15
}

define internal %Slot @fi_Chalk_MOP_Class_STORE_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 2, i64 2, i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_29, i64 0, i64 0), i64 24)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 17)
  %so.m = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_MOP_Class_30, i64 0, i64 0), i64 5)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  call void @t2_dup(%Slot %a2)
  %r = call %Slot @fi_Chalk_MOP_Class_STORE(%Slot %a0, %Slot %a1, %Slot %a2)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  call void @t2_drop(%Slot %a2)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_1(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_1_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_1(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_14(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = add i1 0, 0
  %v3 = call %Slot @t2_box_bool(i1 %v2)
  ret %Slot %v3
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_14_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_14(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_17(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = add i1 0, 0
  %v3 = call %Slot @t2_box_bool(i1 %v2)
  ret %Slot %v3
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_17_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_17(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_18(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_18_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_18(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_19(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_19_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_19(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_2(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_2_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_2(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_21(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_hnew()
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_21_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_21(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_3(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v2)
  ret %Slot %v2
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_3_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_3(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_5(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = add i1 0, 0
  %v3 = call %Slot @t2_box_bool(i1 %v2)
  ret %Slot %v3
}

define internal %Slot @fi_Chalk_MOP_Class___DEFAULT_5_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class___DEFAULT_5(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class___INITFIELDS(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1 = load i1, i1* @t2_want
  %v2 = load i1, i1* @t2_void
  %v3 = add i64 0, 3
  %v4 = call %Slot @t2_aget(%Array* %a0, i64 %v3)
  call void @t2_dup(%Slot %v4)
  %v6 = add i64 0, 2
  %v7 = call %Slot @t2_aget(%Array* %a0, i64 %v6)
  call void @t2_dup(%Slot %v7)
  %v9 = add i64 0, 1
  %v10 = call %Slot @t2_aget(%Array* %a0, i64 %v9)
  call void @t2_dup(%Slot %v10)
  %v12 = call %Array* @t2_new_array()
  %v13 = add i64 0, 0
  %v14 = call %Slot @t2_aget(%Array* %a0, i64 %v13)
  call void @t2_apush(%Array* %v12, %Slot %v14)
  call void @t2_apush(%Array* %v12, %Slot %v10)
  call void @t2_apush(%Array* %v12, %Slot %v7)
  call void @t2_apush(%Array* %v12, %Slot %v4)
  %v19 = add i64 0, 0
  %v20 = call %Slot @t2_aget(%Array* %v12, i64 %v19)
  call void @t2_dup(%Slot %v20)
  call void @t2_cell_set(%Slot* %v0, %Slot %v20)
  call void @t2_drop(%Slot %v20)
  %v24 = add i64 0, 1
  %v25 = call %Slot @t2_aget(%Array* %v12, i64 %v24)
  call void @t2_dup(%Slot %v25)
  call void @t2_drop(%Slot %v25)
  %v28 = add i64 0, 2
  %v29 = call %Slot @t2_aget(%Array* %v12, i64 %v28)
  call void @t2_dup(%Slot %v29)
  call void @t2_drop(%Slot %v29)
  %v32 = add i64 0, 3
  %v33 = call %Slot @t2_aget(%Array* %v12, i64 %v32)
  call void @t2_dup(%Slot %v33)
  call void @t2_drop_array(%Array* %v12)
  call void @t2_drop(%Slot %v33)
  %v37 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_MOP_Class_42, i64 0, i64 0), i64 4)
  %v38 = call i1 @t2_hexists(%Slot %v10, %Str %v37)
  br i1 %v38, label %then1, label %else2
then1:
  br label %join4
else2:
  call void @t2_drop(%Slot %v10)
  %v40 = call %Str @t2_str(i8* getelementptr ([77 x i8], [77 x i8]* @si_Chalk_MOP_Class_43, i64 0, i64 0), i64 76)
  %v41 = call %Slot @t2_stringify(%Slot %v7)
  call void @t2_drop(%Slot %v7)
  %v43 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_43.box to i64))
  %v44 = call %Slot @t2_concat_s(%Slot %v43, %Slot %v41)
  call void @t2_drop(%Slot %v41)
  %v46 = call %Slot @t2_stringify(%Slot %v44)
  call void @t2_drop(%Slot %v44)
  %v48 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_MOP_Class_44, i64 0, i64 0), i64 6)
  %v49 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_44.box to i64))
  %v50 = call %Slot @t2_concat_s(%Slot %v46, %Slot %v49)
  call void @t2_drop(%Slot %v46)
  %v52 = call %Slot @t2_stringify(%Slot %v50)
  call void @t2_drop(%Slot %v50)
  %v54 = call %Slot @t2_stringify(%Slot %v4)
  call void @t2_drop(%Slot %v4)
  %v56 = call %Slot @t2_concat_s(%Slot %v52, %Slot %v54)
  call void @t2_drop(%Slot %v52)
  call void @t2_drop(%Slot %v54)
  %v59 = call %Slot @t2_stringify(%Slot %v56)
  call void @t2_drop(%Slot %v56)
  %v61 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_45, i64 0, i64 0), i64 2)
  %v62 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_45.box to i64))
  %v63 = call %Slot @t2_concat_s(%Slot %v59, %Slot %v62)
  call void @t2_drop(%Slot %v59)
  %v65 = call %Str @t2_str(i8* getelementptr ([45 x i8], [45 x i8]* @si_Chalk_MOP_Class_46, i64 0, i64 0), i64 44)
  %v66 = call %Slot @t2_die_value(%Slot %v63, %Str %v65)
  call void @t2_drop(%Slot %v63)
  call void @t2_die_unwind_slot(%Slot %v66)
  call void @t2_drop(%Slot %v66)
  %v70 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v70)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v70
dead3:
  unreachable
join4:
  %v73 = call %Slot @t2_hdelete(%Slot %v10, %Str %v37)
  %v74 = load %Slot, %Slot* %v0
  call void @t2_dup(%Slot %v74)
  %v76 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_7, i64 0, i64 0), i64 24)
  call void @t2_hset(%Slot %v74, %Str %v76, %Slot %v73)
  call void @t2_drop(%Slot %v73)
  %v79 = call %Str @t2_str(i8* getelementptr ([11 x i8], [11 x i8]* @si_Chalk_MOP_Class_47, i64 0, i64 0), i64 10)
  %v80 = call i1 @t2_hexists(%Slot %v10, %Str %v79)
  br i1 %v80, label %then5, label %else6
then5:
  %v81 = call %Slot @t2_hdelete(%Slot %v10, %Str %v79)
  br label %join9
else6:
  %v82 = load %Slot, %Slot* %v0
  %v83 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_1(%Slot %v82)
  %v84 = load i1, i1* @t2_dying
  br i1 %v84, label %unwind7, label %cont8
unwind7:
  call void @t2_drop(%Slot %v83)
  call void @t2_drop(%Slot %v74)
  call void @t2_drop(%Slot %v10)
  call void @t2_drop(%Slot %v7)
  call void @t2_drop(%Slot %v4)
  %v90 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v90)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v90
cont8:
  br label %join9
join9:
  %v93 = phi %Slot [ %v81, %then5 ], [ %v83, %cont8 ]
  %v94 = call %Str @t2_str(i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_MOP_Class_48, i64 0, i64 0), i64 30)
  call void @t2_hset(%Slot %v74, %Str %v94, %Slot %v93)
  call void @t2_drop(%Slot %v93)
  %v97 = call %Str @t2_str(i8* getelementptr ([12 x i8], [12 x i8]* @si_Chalk_MOP_Class_49, i64 0, i64 0), i64 11)
  %v98 = call i1 @t2_hexists(%Slot %v10, %Str %v97)
  br i1 %v98, label %then10, label %else11
then10:
  %v99 = call %Slot @t2_hdelete(%Slot %v10, %Str %v97)
  br label %join14
else11:
  %v100 = load %Slot, %Slot* %v0
  %v101 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_2(%Slot %v100)
  %v102 = load i1, i1* @t2_dying
  br i1 %v102, label %unwind12, label %cont13
unwind12:
  call void @t2_drop(%Slot %v101)
  call void @t2_drop(%Slot %v74)
  call void @t2_drop(%Slot %v10)
  call void @t2_drop(%Slot %v7)
  call void @t2_drop(%Slot %v4)
  %v108 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v108)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v108
cont13:
  br label %join14
join14:
  %v111 = phi %Slot [ %v99, %then10 ], [ %v101, %cont13 ]
  %v112 = call %Str @t2_str(i8* getelementptr ([32 x i8], [32 x i8]* @si_Chalk_MOP_Class_50, i64 0, i64 0), i64 31)
  call void @t2_hset(%Slot %v74, %Str %v112, %Slot %v111)
  call void @t2_drop(%Slot %v111)
  %v115 = call %Str @t2_str(i8* getelementptr ([8 x i8], [8 x i8]* @si_Chalk_MOP_Class_51, i64 0, i64 0), i64 7)
  %v116 = call i1 @t2_hexists(%Slot %v10, %Str %v115)
  br i1 %v116, label %then15, label %else16
then15:
  %v117 = call %Slot @t2_hdelete(%Slot %v10, %Str %v115)
  br label %join19
else16:
  %v118 = load %Slot, %Slot* %v0
  %v119 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_3(%Slot %v118)
  %v120 = load i1, i1* @t2_dying
  br i1 %v120, label %unwind17, label %cont18
unwind17:
  call void @t2_drop(%Slot %v119)
  call void @t2_drop(%Slot %v74)
  call void @t2_drop(%Slot %v10)
  call void @t2_drop(%Slot %v7)
  call void @t2_drop(%Slot %v4)
  %v126 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v126)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v126
cont18:
  br label %join19
join19:
  %v129 = phi %Slot [ %v117, %then15 ], [ %v119, %cont18 ]
  %v130 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_52, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v74, %Str %v130, %Slot %v129)
  call void @t2_drop(%Slot %v129)
  %v133 = call %Str @t2_str(i8* getelementptr ([4 x i8], [4 x i8]* @si_Chalk_MOP_Class_53, i64 0, i64 0), i64 3)
  %v134 = call i1 @t2_hexists(%Slot %v10, %Str %v133)
  br i1 %v134, label %then20, label %else21
then20:
  call void @t2_drop(%Slot %v7)
  call void @t2_drop(%Slot %v4)
  br label %join23
else21:
  call void @t2_drop(%Slot %v74)
  call void @t2_drop(%Slot %v10)
  %v139 = call %Str @t2_str(i8* getelementptr ([76 x i8], [76 x i8]* @si_Chalk_MOP_Class_54, i64 0, i64 0), i64 75)
  %v140 = call %Slot @t2_stringify(%Slot %v7)
  call void @t2_drop(%Slot %v7)
  %v142 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_54.box to i64))
  %v143 = call %Slot @t2_concat_s(%Slot %v142, %Slot %v140)
  call void @t2_drop(%Slot %v140)
  %v145 = call %Slot @t2_stringify(%Slot %v143)
  call void @t2_drop(%Slot %v143)
  %v147 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_MOP_Class_44, i64 0, i64 0), i64 6)
  %v148 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_44.box to i64))
  %v149 = call %Slot @t2_concat_s(%Slot %v145, %Slot %v148)
  call void @t2_drop(%Slot %v145)
  %v151 = call %Slot @t2_stringify(%Slot %v149)
  call void @t2_drop(%Slot %v149)
  %v153 = call %Slot @t2_stringify(%Slot %v4)
  call void @t2_drop(%Slot %v4)
  %v155 = call %Slot @t2_concat_s(%Slot %v151, %Slot %v153)
  call void @t2_drop(%Slot %v151)
  call void @t2_drop(%Slot %v153)
  %v158 = call %Slot @t2_stringify(%Slot %v155)
  call void @t2_drop(%Slot %v155)
  %v160 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_45, i64 0, i64 0), i64 2)
  %v161 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_45.box to i64))
  %v162 = call %Slot @t2_concat_s(%Slot %v158, %Slot %v161)
  call void @t2_drop(%Slot %v158)
  %v164 = call %Str @t2_str(i8* getelementptr ([45 x i8], [45 x i8]* @si_Chalk_MOP_Class_55, i64 0, i64 0), i64 44)
  %v165 = call %Slot @t2_die_value(%Slot %v162, %Str %v164)
  call void @t2_drop(%Slot %v162)
  call void @t2_die_unwind_slot(%Slot %v165)
  call void @t2_drop(%Slot %v165)
  %v169 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v169)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v169
dead22:
  unreachable
join23:
  %v172 = call %Slot @t2_hdelete(%Slot %v10, %Str %v133)
  %v173 = call %Str @t2_str(i8* getelementptr ([24 x i8], [24 x i8]* @si_Chalk_MOP_Class_56, i64 0, i64 0), i64 23)
  call void @t2_hset(%Slot %v74, %Str %v173, %Slot %v172)
  call void @t2_drop(%Slot %v172)
  %v176 = call %Str @t2_str(i8* getelementptr ([9 x i8], [9 x i8]* @si_Chalk_MOP_Class_57, i64 0, i64 0), i64 8)
  %v177 = call i1 @t2_hexists(%Slot %v10, %Str %v176)
  br i1 %v177, label %then24, label %else25
then24:
  %v178 = call %Slot @t2_hdelete(%Slot %v10, %Str %v176)
  call void @t2_drop(%Slot %v10)
  br label %join28
else25:
  call void @t2_drop(%Slot %v10)
  %v181 = load %Slot, %Slot* %v0
  %v182 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_5(%Slot %v181)
  %v183 = load i1, i1* @t2_dying
  br i1 %v183, label %unwind26, label %cont27
unwind26:
  call void @t2_drop(%Slot %v182)
  call void @t2_drop(%Slot %v74)
  %v186 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v186)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v186
cont27:
  br label %join28
join28:
  %v189 = phi %Slot [ %v178, %then24 ], [ %v182, %cont27 ]
  %v190 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_58, i64 0, i64 0), i64 28)
  call void @t2_hset(%Slot %v74, %Str %v190, %Slot %v189)
  call void @t2_drop(%Slot %v189)
  %v193 = call %Array* @t2_new_array()
  %v194 = call %Slot @t2_aref(%Array* %v193)
  call void @t2_dup(%Slot %v194)
  call void @t2_drop_array(%Array* %v193)
  %v197 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_MOP_Class_59, i64 0, i64 0), i64 26)
  call void @t2_hset(%Slot %v74, %Str %v197, %Slot %v194)
  call void @t2_drop(%Slot %v194)
  %v200 = call %Array* @t2_new_array()
  %v201 = call %Slot @t2_aref(%Array* %v200)
  call void @t2_dup(%Slot %v201)
  call void @t2_drop_array(%Array* %v200)
  %v204 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_60, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v74, %Str %v204, %Slot %v201)
  call void @t2_drop(%Slot %v201)
  %v207 = call %Array* @t2_new_array()
  %v208 = call %Slot @t2_aref(%Array* %v207)
  call void @t2_dup(%Slot %v208)
  call void @t2_drop_array(%Array* %v207)
  %v211 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_61, i64 0, i64 0), i64 24)
  call void @t2_hset(%Slot %v74, %Str %v211, %Slot %v208)
  call void @t2_drop(%Slot %v208)
  %v214 = call %Array* @t2_new_array()
  %v215 = call %Slot @t2_aref(%Array* %v214)
  call void @t2_dup(%Slot %v215)
  call void @t2_drop_array(%Array* %v214)
  %v218 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_62, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v74, %Str %v218, %Slot %v215)
  call void @t2_drop(%Slot %v215)
  %v221 = call %Array* @t2_new_array()
  %v222 = call %Slot @t2_aref(%Array* %v221)
  call void @t2_dup(%Slot %v222)
  call void @t2_drop_array(%Array* %v221)
  %v225 = call %Str @t2_str(i8* getelementptr ([34 x i8], [34 x i8]* @si_Chalk_MOP_Class_63, i64 0, i64 0), i64 33)
  call void @t2_hset(%Slot %v74, %Str %v225, %Slot %v222)
  call void @t2_drop(%Slot %v222)
  %v228 = call %Array* @t2_new_array()
  %v229 = call %Slot @t2_aref(%Array* %v228)
  call void @t2_dup(%Slot %v229)
  call void @t2_drop_array(%Array* %v228)
  %v232 = call %Str @t2_str(i8* getelementptr ([37 x i8], [37 x i8]* @si_Chalk_MOP_Class_64, i64 0, i64 0), i64 36)
  call void @t2_hset(%Slot %v74, %Str %v232, %Slot %v229)
  call void @t2_drop(%Slot %v229)
  %v235 = call %Array* @t2_new_array()
  %v236 = call %Slot @t2_aref(%Array* %v235)
  call void @t2_dup(%Slot %v236)
  call void @t2_drop_array(%Array* %v235)
  %v239 = call %Str @t2_str(i8* getelementptr ([31 x i8], [31 x i8]* @si_Chalk_MOP_Class_65, i64 0, i64 0), i64 30)
  call void @t2_hset(%Slot %v74, %Str %v239, %Slot %v236)
  call void @t2_drop(%Slot %v236)
  %v242 = call %Array* @t2_new_array()
  %v243 = call %Slot @t2_aref(%Array* %v242)
  call void @t2_dup(%Slot %v243)
  call void @t2_drop_array(%Array* %v242)
  %v246 = call %Str @t2_str(i8* getelementptr ([34 x i8], [34 x i8]* @si_Chalk_MOP_Class_66, i64 0, i64 0), i64 33)
  call void @t2_hset(%Slot %v74, %Str %v246, %Slot %v243)
  call void @t2_drop(%Slot %v243)
  %v249 = load %Slot, %Slot* %v0
  %v250 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_14(%Slot %v249)
  %v251 = load i1, i1* @t2_dying
  br i1 %v251, label %unwind29, label %cont30
unwind29:
  call void @t2_drop(%Slot %v250)
  call void @t2_drop(%Slot %v74)
  %v254 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v254)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v254
cont30:
  %v257 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_MOP_Class_36, i64 0, i64 0), i64 26)
  call void @t2_hset(%Slot %v74, %Str %v257, %Slot %v250)
  call void @t2_drop(%Slot %v250)
  %v260 = call %Array* @t2_new_array()
  %v261 = call %Slot @t2_aref(%Array* %v260)
  call void @t2_dup(%Slot %v261)
  call void @t2_drop_array(%Array* %v260)
  %v264 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_67, i64 0, i64 0), i64 28)
  call void @t2_hset(%Slot %v74, %Str %v264, %Slot %v261)
  call void @t2_drop(%Slot %v261)
  %v267 = call %Slot @t2_hnew()
  %v268 = call %Str @t2_str(i8* getelementptr ([30 x i8], [30 x i8]* @si_Chalk_MOP_Class_68, i64 0, i64 0), i64 29)
  call void @t2_hset(%Slot %v74, %Str %v268, %Slot %v267)
  call void @t2_drop(%Slot %v267)
  %v271 = load %Slot, %Slot* %v0
  %v272 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_17(%Slot %v271)
  %v273 = load i1, i1* @t2_dying
  br i1 %v273, label %unwind31, label %cont32
unwind31:
  call void @t2_drop(%Slot %v272)
  call void @t2_drop(%Slot %v74)
  %v276 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v276)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v276
cont32:
  %v279 = call %Str @t2_str(i8* getelementptr ([38 x i8], [38 x i8]* @si_Chalk_MOP_Class_69, i64 0, i64 0), i64 37)
  call void @t2_hset(%Slot %v74, %Str %v279, %Slot %v272)
  call void @t2_drop(%Slot %v272)
  %v282 = load %Slot, %Slot* %v0
  %v283 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_18(%Slot %v282)
  %v284 = load i1, i1* @t2_dying
  br i1 %v284, label %unwind33, label %cont34
unwind33:
  call void @t2_drop(%Slot %v283)
  call void @t2_drop(%Slot %v74)
  %v287 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v287)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v287
cont34:
  %v290 = call %Str @t2_str(i8* getelementptr ([32 x i8], [32 x i8]* @si_Chalk_MOP_Class_70, i64 0, i64 0), i64 31)
  call void @t2_hset(%Slot %v74, %Str %v290, %Slot %v283)
  call void @t2_drop(%Slot %v283)
  %v293 = load %Slot, %Slot* %v0
  %v294 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_19(%Slot %v293)
  %v295 = load i1, i1* @t2_dying
  br i1 %v295, label %unwind35, label %cont36
unwind35:
  call void @t2_drop(%Slot %v294)
  call void @t2_drop(%Slot %v74)
  %v298 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v298)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v298
cont36:
  %v301 = call %Str @t2_str(i8* getelementptr ([32 x i8], [32 x i8]* @si_Chalk_MOP_Class_71, i64 0, i64 0), i64 31)
  call void @t2_hset(%Slot %v74, %Str %v301, %Slot %v294)
  call void @t2_drop(%Slot %v294)
  %v304 = call %Slot @t2_slot(i8 0, i64 0)
  %v305 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_17, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %v74, %Str %v305, %Slot %v304)
  %v307 = load %Slot, %Slot* %v0
  %v308 = call %Slot @fi_Chalk_MOP_Class___DEFAULT_21(%Slot %v307)
  %v309 = load i1, i1* @t2_dying
  br i1 %v309, label %unwind37, label %cont38
unwind37:
  call void @t2_drop(%Slot %v308)
  call void @t2_drop(%Slot %v74)
  %v312 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v312)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v312
cont38:
  %v315 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_MOP_Class_18, i64 0, i64 0), i64 35)
  call void @t2_hset(%Slot %v74, %Str %v315, %Slot %v308)
  call void @t2_drop(%Slot %v74)
  call void @t2_drop(%Slot %v308)
  %v319 = call %Array* @t2_new_array()
  %v320 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v319, %Array* %v320)
  call void @t2_drop_array(%Array* %v320)
  %v323 = call %Slot @t2_aref(%Array* %v319)
  %v324 = select i1 %v1, %Slot %v323, %Slot %v304
  call void @t2_dup(%Slot %v324)
  call void @t2_drop_array(%Array* %v319)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  ret %Slot %v324
}

define internal %Slot @fi_Chalk_MOP_Class___INITFIELDS_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_MOP_Class___INITFIELDS(%Array* %args)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_MOP_Class__assert_unsealed(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_MOP_Class_36, i64 0, i64 0), i64 26)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call i1 @t2_truth_slot(%Slot %v3)
  br i1 %v4, label %then1, label %else3
then1:
  %v5 = call %Str @t2_str(i8* getelementptr ([20 x i8], [20 x i8]* @si_Chalk_MOP_Class_37, i64 0, i64 0), i64 19)
  %v6 = call %Slot @t2_stringify(%Slot %a1)
  %v7 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_37.box to i64))
  %v8 = call %Slot @t2_concat_s(%Slot %v7, %Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v10 = call %Slot @t2_stringify(%Slot %v8)
  call void @t2_drop(%Slot %v8)
  %v12 = call %Str @t2_str(i8* getelementptr ([19 x i8], [19 x i8]* @si_Chalk_MOP_Class_38, i64 0, i64 0), i64 18)
  %v13 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_38.box to i64))
  %v14 = call %Slot @t2_concat_s(%Slot %v10, %Slot %v13)
  call void @t2_drop(%Slot %v10)
  %v16 = call %Slot @t2_stringify(%Slot %v14)
  call void @t2_drop(%Slot %v14)
  %v18 = call %Str @t2_str(i8* getelementptr ([25 x i8], [25 x i8]* @si_Chalk_MOP_Class_7, i64 0, i64 0), i64 24)
  %v19 = call %Slot @t2_hget(%Slot %a0, %Str %v18)
  %v20 = call %Slot @t2_stringify(%Slot %v19)
  %v21 = call %Slot @t2_concat_s(%Slot %v16, %Slot %v20)
  call void @t2_drop(%Slot %v16)
  call void @t2_drop(%Slot %v20)
  %v24 = call %Slot @t2_stringify(%Slot %v21)
  call void @t2_drop(%Slot %v21)
  %v26 = call %Str @t2_str(i8* getelementptr ([6 x i8], [6 x i8]* @si_Chalk_MOP_Class_39, i64 0, i64 0), i64 5)
  %v27 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_39.box to i64))
  %v28 = call %Slot @t2_concat_s(%Slot %v24, %Slot %v27)
  call void @t2_drop(%Slot %v24)
  %v30 = call %Slot @t2_stringify(%Slot %v28)
  call void @t2_drop(%Slot %v28)
  %v32 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_40, i64 0, i64 0), i64 28)
  %v33 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_40.box to i64))
  %v34 = call %Slot @t2_concat_s(%Slot %v30, %Slot %v33)
  call void @t2_drop(%Slot %v30)
  %v36 = call %Str @t2_str(i8* getelementptr ([37 x i8], [37 x i8]* @si_Chalk_MOP_Class_41, i64 0, i64 0), i64 36)
  %v37 = call %Slot @t2_die_value(%Slot %v34, %Str %v36)
  call void @t2_drop(%Slot %v34)
  call void @t2_die_unwind_slot(%Slot %v37)
  call void @t2_drop(%Slot %v37)
  %v41 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v41)
  ret %Slot %v41
dead2:
  unreachable
else3:
  br label %join4
join4:
  %v43 = call %Array* @t2_new_array()
  %v44 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v43, %Array* %v44)
  call void @t2_drop_array(%Array* %v44)
  %v47 = call %Slot @t2_aref(%Array* %v43)
  %v48 = call %Slot @t2_slot(i8 0, i64 0)
  %v49 = select i1 %v0, %Slot %v47, %Slot %v48
  call void @t2_dup(%Slot %v49)
  call void @t2_drop_array(%Array* %v43)
  ret %Slot %v49
}

define internal %Slot @fi_Chalk_MOP_Class__assert_unsealed_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_MOP_Class_34, i64 0, i64 0), i64 35)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 17)
  %so.m = call %Str @t2_str(i8* getelementptr ([17 x i8], [17 x i8]* @si_Chalk_MOP_Class_35, i64 0, i64 0), i64 16)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_MOP_Class__assert_unsealed(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_MOP_Class__refuse(%Slot %a0) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([29 x i8], [29 x i8]* @si_Chalk_MOP_Class_4, i64 0, i64 0), i64 28)
  %v3 = call %Slot @t2_stringify(%Slot %a0)
  %v4 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_4.box to i64))
  %v5 = call %Slot @t2_concat_s(%Slot %v4, %Slot %v3)
  call void @t2_drop(%Slot %v3)
  %v7 = call %Slot @t2_stringify(%Slot %v5)
  call void @t2_drop(%Slot %v5)
  %v9 = call %Str @t2_str(i8* getelementptr ([2 x i8], [2 x i8]* @si_Chalk_MOP_Class_5, i64 0, i64 0), i64 1)
  %v10 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_5.box to i64))
  %v11 = call %Slot @t2_concat_s(%Slot %v7, %Slot %v10)
  call void @t2_drop(%Slot %v7)
  %v13 = call %Slot @t2_stringify(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v15 = call %Str @t2_slot_str_own(%Slot %v13)
  call void @t2_drop(%Slot %v13)
  call void @t2_eprint(%Str %v15)
  call void @t2_drop_str(%Str %v15)
  %v19 = add i64 0, 1
  %v20 = add i64 0, 255
  call void @t2_exit_sub(i64 %v20)
  unreachable
dead1:
  unreachable
}

define internal %Slot @fi_Chalk_MOP_Class__refuse_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 0, i64 1, i64 1, i8* getelementptr ([27 x i8], [27 x i8]* @si_Chalk_MOP_Class_3, i64 0, i64 0), i64 26)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %r = call %Slot @fi_Chalk_MOP_Class__refuse(%Slot %a0)
  call void @t2_drop(%Slot %a0)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class_declare_symbols(%Slot %a0, %Slot %a1, %Slot %a2) {
entry0:
  %v0 = call %Slot @t2_hnew()
  %v1 = call %Slot @t2_hnew()
  %v2 = load i1, i1* @t2_want
  %v3 = load i1, i1* @t2_void
  %v4 = call %Str @t2_str(i8* getelementptr ([16 x i8], [16 x i8]* @si_Chalk_MOP_Class_33, i64 0, i64 0), i64 15)
  %v5 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_33.box to i64))
  %v6 = add i1 0, 0
  %v7 = add i1 0, 1
  store i1 %v6, i1* @t2_want
  store i1 %v7, i1* @t2_void
  %v9 = call %Slot @fi_Chalk_MOP_Class__assert_unsealed(%Slot %a0, %Slot %v5)
  call void @t2_drop(%Slot %v9)
  %v11 = load i1, i1* @t2_dying
  br i1 %v11, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v1)
  call void @t2_drop(%Slot %v0)
  %v14 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v14)
  ret %Slot %v14
cont2:
  %v16 = call %Array* @t2_hpairs(%Slot %a1)
  call void @t2_drop_array(%Array* %v16)
  %v18 = call %Slot @t2_hderef_r(%Slot %a1)
  %v19 = call %Array* @t2_hkeys(%Slot %v18)
  call void @t2_drop(%Slot %v18)
  %v21 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v21, %Array* %v19)
  call void @t2_drop_array(%Array* %v19)
  %v24 = add i64 0, 0
  br label %loop3
loop3:
  %v25 = phi i64 [ %v24, %cont2 ], [ %v38, %body4 ]
  %v26 = call i64 @t2_alen(%Array* %v21)
  %v27 = icmp sgt i64 %v26, %v25
  br i1 %v27, label %body4, label %exit5
body4:
  %v28 = call %Slot @t2_aget(%Array* %v21, i64 %v25)
  %v29 = call %Str @t2_slot_key(%Slot %v28)
  %v30 = call %Slot @t2_hget(%Slot %a1, %Str %v29)
  call void @t2_dup(%Slot %v30)
  %v32 = call %Str @t2_slot_key(%Slot %v28)
  call void @t2_drop_str(%Str %v29)
  call void @t2_hset(%Slot %v1, %Str %v32, %Slot %v30)
  call void @t2_drop_str(%Str %v32)
  call void @t2_drop(%Slot %v30)
  %v37 = add i64 0, 1
  %v38 = add i64 %v25, %v37
  br label %loop3
exit5:
  call void @t2_drop_array(%Array* %v21)
  %v40 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_17, i64 0, i64 0), i64 27)
  call void @t2_hset(%Slot %a0, %Str %v40, %Slot %v1)
  call void @t2_drop(%Slot %v1)
  %v43 = call %Array* @t2_aderef(%Slot %a2)
  call void @t2_dup_array(%Array* %v43)
  br label %loop6
loop6:
  %v45 = phi i64 [ %v24, %exit5 ], [ %v54, %body7 ]
  %v46 = call i64 @t2_alen(%Array* %v43)
  %v47 = icmp sgt i64 %v46, %v45
  br i1 %v47, label %body7, label %exit8
body7:
  %v48 = add i64 0, 1
  %v49 = call %Slot @t2_box_i64(i64 %v48)
  %v50 = call %Slot @t2_aget(%Array* %v43, i64 %v45)
  %v51 = call %Str @t2_slot_key(%Slot %v50)
  call void @t2_hset(%Slot %v0, %Str %v51, %Slot %v49)
  call void @t2_drop_str(%Str %v51)
  %v54 = add i64 %v45, %v48
  br label %loop6
exit8:
  call void @t2_drop_array(%Array* %v43)
  %v56 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_MOP_Class_18, i64 0, i64 0), i64 35)
  call void @t2_hset(%Slot %a0, %Str %v56, %Slot %v0)
  call void @t2_drop(%Slot %v0)
  %v59 = call %Array* @t2_new_array()
  %v60 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v59, %Array* %v60)
  call void @t2_drop_array(%Array* %v60)
  %v63 = call %Slot @t2_aref(%Array* %v59)
  %v64 = call %Slot @t2_slot(i8 0, i64 0)
  %v65 = select i1 %v2, %Slot %v63, %Slot %v64
  call void @t2_dup(%Slot %v65)
  call void @t2_drop_array(%Array* %v59)
  ret %Slot %v65
}

define internal %Slot @fi_Chalk_MOP_Class_declare_symbols_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 2, i64 2, i8* getelementptr ([35 x i8], [35 x i8]* @si_Chalk_MOP_Class_32, i64 0, i64 0), i64 34)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 17)
  %so.m = call %Str @t2_str(i8* getelementptr ([16 x i8], [16 x i8]* @si_Chalk_MOP_Class_33, i64 0, i64 0), i64 15)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %a2 = call %Slot @t2_aget(%Array* %args, i64 2)
  call void @t2_dup(%Slot %a2)
  %r = call %Slot @fi_Chalk_MOP_Class_declare_symbols(%Slot %a0, %Slot %a1, %Slot %a2)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  call void @t2_drop(%Slot %a2)
  ret %Slot %r
}

define internal %Slot @fi_Chalk_MOP_Class_has_symbol(%Slot %a0, %Slot %a1) {
entry0:
  %v0 = load i1, i1* @t2_want
  %v1 = load i1, i1* @t2_void
  %v2 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_17, i64 0, i64 0), i64 27)
  %v3 = call %Slot @t2_hget(%Slot %a0, %Str %v2)
  %v4 = call i1 @t2_defined(%Slot %v3)
  br i1 %v4, label %then1, label %else2
then1:
  %v5 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_MOP_Class_18, i64 0, i64 0), i64 35)
  %v6 = call %Slot @t2_hget(%Slot %a0, %Str %v5)
  %v7 = call %Str @t2_slot_key(%Slot %a1)
  %v8 = call %Slot @t2_hget(%Slot %v6, %Str %v7)
  %v9 = call i1 @t2_truth_slot(%Slot %v8)
  call void @t2_drop_str(%Str %v7)
  %v11 = add i1 0, 0
  %v12 = icmp eq i1 %v9, %v11
  %v13 = call %Slot @t2_box_bool(i1 %v12)
  br label %join3
else2:
  %v14 = call %Slot @t2_box_bool(i1 %v4)
  br label %join3
join3:
  %v15 = phi %Slot [ %v14, %else2 ], [ %v13, %then1 ]
  %v16 = call i1 @t2_truth_slot(%Slot %v15)
  call void @t2_drop(%Slot %v15)
  %v18 = add i1 0, 0
  %v19 = icmp eq i1 %v16, %v18
  %v20 = call %Slot @t2_box_bool(i1 %v19)
  %v21 = call i1 @t2_truth_slot(%Slot %v20)
  call void @t2_drop(%Slot %v20)
  br i1 %v21, label %then4, label %else5
then4:
  %v23 = call %Slot @t2_slot(i8 0, i64 0)
  br label %join9
else5:
  %v24 = call %Str @t2_str(i8* getelementptr ([28 x i8], [28 x i8]* @si_Chalk_MOP_Class_17, i64 0, i64 0), i64 27)
  %v25 = call %Slot @t2_hget(%Slot %a0, %Str %v24)
  %v26 = call %Str @t2_slot_key(%Slot %a1)
  %v27 = call i1 @t2_hexists(%Slot %v25, %Str %v26)
  call void @t2_drop_str(%Str %v26)
  br i1 %v27, label %then6, label %else7
then6:
  %v29 = add i64 0, 1
  br label %join8
else7:
  %v30 = add i64 0, 0
  br label %join8
join8:
  %v31 = phi i64 [ %v29, %then6 ], [ %v30, %else7 ]
  %v32 = call %Slot @t2_box_i64(i64 %v31)
  br label %join9
join9:
  %v33 = phi %Slot [ %v23, %then4 ], [ %v32, %join8 ]
  call void @t2_dup(%Slot %v33)
  ret %Slot %v33
}

define internal %Slot @fi_Chalk_MOP_Class_has_symbol_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %aok = call i1 @t2_arity(%Array* %args, i64 1, i64 1, i64 1, i8* getelementptr ([30 x i8], [30 x i8]* @si_Chalk_MOP_Class_15, i64 0, i64 0), i64 29)
  br i1 %aok, label %call, label %bad
bad:
  ret %Slot zeroinitializer
call:
  %so.c = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 17)
  %so.m = call %Str @t2_str(i8* getelementptr ([11 x i8], [11 x i8]* @si_Chalk_MOP_Class_16, i64 0, i64 0), i64 10)
  %so.s = call %Slot @t2_aget(%Array* %args, i64 0)
  %so = call i1 @t2_self_ok(%Slot %so.s, %Str %so.c, %Str %so.m, %Str zeroinitializer, i1 0)
  br i1 %so, label %self, label %noself
noself:
  ret %Slot zeroinitializer
self:
  %a0 = call %Slot @t2_aget(%Array* %args, i64 0)
  call void @t2_dup(%Slot %a0)
  %a1 = call %Slot @t2_aget(%Array* %args, i64 1)
  call void @t2_dup(%Slot %a1)
  %r = call %Slot @fi_Chalk_MOP_Class_has_symbol(%Slot %a0, %Slot %a1)
  call void @t2_drop(%Slot %a0)
  call void @t2_drop(%Slot %a1)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

define internal %Slot @fi_Chalk_MOP_Class_new(%Array* %a0) {
entry0:
  %v0.s = alloca %HScalar  ; my $line
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v0.s
  %v0 = getelementptr %HScalar, %HScalar* %v0.s, i32 0, i32 1, i32 0
  %v1.s = alloca %HScalar  ; my $file
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v1.s
  %v1 = getelementptr %HScalar, %HScalar* %v1.s, i32 0, i32 1, i32 0
  %v2.s = alloca %HScalar  ; my $self
  store %HScalar { i64 8372931706524532736, %Scalar zeroinitializer }, %HScalar* %v2.s
  %v2 = getelementptr %HScalar, %HScalar* %v2.s, i32 0, i32 1, i32 0
  %v3 = load i1, i1* @t2_want
  %v4 = load i1, i1* @t2_void
  %v5 = add i64 0, 0
  %v6 = call %Slot @t2_aget(%Array* %a0, i64 %v5)
  call void @t2_dup(%Slot %v6)
  call void @t2_drop(%Slot %v6)
  %v9 = add i64 0, 1
  %v10 = call %Array* @t2_args_from(%Array* %a0, i64 %v9)
  %v11 = call %Slot @t2_hnew()
  call void @t2_hfroma(%Slot %v11, %Array* %v10)
  call void @t2_drop_array(%Array* %v10)
  %v14 = call %Slot @t2_hnew()
  %v15 = call %Str @t2_str(i8* getelementptr ([18 x i8], [18 x i8]* @si_Chalk_MOP_Class_1, i64 0, i64 0), i64 17)
  %v16 = call %Slot @t2_bless(%Slot %v14, %Str %v15)
  call void @t2_dup(%Slot %v16)
  call void @t2_drop(%Slot %v14)
  call void @t2_cell_set(%Slot* %v2, %Slot %v16)
  call void @t2_drop(%Slot %v16)
  %v21 = add i64 0, 0
  %v22 = call %Array* @t2_caller(i64 %v21)
  %v23 = call %Array* @t2_new_array()
  call void @t2_aappend(%Array* %v23, %Array* %v22)
  call void @t2_drop_array(%Array* %v22)
  %v26 = add i64 0, 1
  %v27 = call %Slot @t2_aget(%Array* %v23, i64 %v26)
  call void @t2_dup(%Slot %v27)
  call void @t2_cell_set(%Slot* %v1, %Slot %v27)
  call void @t2_drop(%Slot %v27)
  %v31 = add i64 0, 2
  %v32 = call %Slot @t2_aget(%Array* %v23, i64 %v31)
  call void @t2_dup(%Slot %v32)
  call void @t2_drop_array(%Array* %v23)
  call void @t2_cell_set(%Slot* %v0, %Slot %v32)
  call void @t2_drop(%Slot %v32)
  %v37 = call %Array* @t2_new_args()
  %v38 = call %Slot @t2_sref(%Slot* %v2)
  call void @t2_apush_alias(%Array* %v37, %Slot %v38)
  %v40 = call %Slot @t2_fresh(%Slot %v11)
  call void @t2_apush_alias(%Array* %v37, %Slot %v40)
  call void @t2_drop(%Slot %v40)
  %v43 = call %Slot @t2_sref(%Slot* %v1)
  call void @t2_apush_alias(%Array* %v37, %Slot %v43)
  %v45 = call %Slot @t2_sref(%Slot* %v0)
  call void @t2_apush_alias(%Array* %v37, %Slot %v45)
  %v47 = add i1 0, 0
  %v48 = add i1 0, 1
  store i1 %v47, i1* @t2_want
  store i1 %v48, i1* @t2_void
  %v50 = call %Slot @fi_Chalk_MOP_Class___INITFIELDS(%Array* %v37)
  call void @t2_drop_array(%Array* %v37)
  call void @t2_drop(%Slot %v50)
  %v53 = load i1, i1* @t2_dying
  br i1 %v53, label %unwind1, label %cont2
unwind1:
  call void @t2_drop(%Slot %v11)
  %v55 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v55)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v55
cont2:
  %v60 = call i64 @t2_hcount(%Slot %v11)
  %v61 = call i1 @t2_truth_i64(i64 %v60)
  br i1 %v61, label %then3, label %else5
then3:
  %v62 = call %Str @t2_str(i8* getelementptr ([62 x i8], [62 x i8]* @si_Chalk_MOP_Class_72, i64 0, i64 0), i64 61)
  %v63 = call %Array* @t2_hkeys(%Slot %v11)
  call void @t2_drop(%Slot %v11)
  %v65 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_73, i64 0, i64 0), i64 2)
  %v66 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_73.box to i64))
  %v67 = call %Slot @t2_join_s(%Slot %v66, %Array* %v63)
  call void @t2_drop_array(%Array* %v63)
  %v69 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_72.box to i64))
  %v70 = call %Slot @t2_concat_s(%Slot %v69, %Slot %v67)
  call void @t2_drop(%Slot %v67)
  %v72 = call %Str @t2_str(i8* getelementptr ([5 x i8], [5 x i8]* @si_Chalk_MOP_Class_74, i64 0, i64 0), i64 4)
  %v73 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_74.box to i64))
  %v74 = call %Slot @t2_concat_s(%Slot %v70, %Slot %v73)
  call void @t2_drop(%Slot %v70)
  %v76 = load %Slot, %Slot* %v1
  %v77 = call %Slot @t2_stringify(%Slot %v76)
  %v78 = call %Slot @t2_concat_s(%Slot %v74, %Slot %v77)
  call void @t2_drop(%Slot %v74)
  call void @t2_drop(%Slot %v77)
  %v81 = call %Slot @t2_stringify(%Slot %v78)
  call void @t2_drop(%Slot %v78)
  %v83 = call %Str @t2_str(i8* getelementptr ([7 x i8], [7 x i8]* @si_Chalk_MOP_Class_44, i64 0, i64 0), i64 6)
  %v84 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_44.box to i64))
  %v85 = call %Slot @t2_concat_s(%Slot %v81, %Slot %v84)
  call void @t2_drop(%Slot %v81)
  %v87 = call %Slot @t2_stringify(%Slot %v85)
  call void @t2_drop(%Slot %v85)
  %v89 = load %Slot, %Slot* %v0
  %v90 = call %Slot @t2_stringify(%Slot %v89)
  %v91 = call %Slot @t2_concat_s(%Slot %v87, %Slot %v90)
  call void @t2_drop(%Slot %v87)
  call void @t2_drop(%Slot %v90)
  %v94 = call %Slot @t2_stringify(%Slot %v91)
  call void @t2_drop(%Slot %v91)
  %v96 = call %Str @t2_str(i8* getelementptr ([3 x i8], [3 x i8]* @si_Chalk_MOP_Class_45, i64 0, i64 0), i64 2)
  %v97 = call %Slot @t2_slot(i8 3, i64 ptrtoint (%Str* @si_Chalk_MOP_Class_45.box to i64))
  %v98 = call %Slot @t2_concat_s(%Slot %v94, %Slot %v97)
  call void @t2_drop(%Slot %v94)
  %v100 = call %Str @t2_str(i8* getelementptr ([36 x i8], [36 x i8]* @si_Chalk_MOP_Class_75, i64 0, i64 0), i64 35)
  %v101 = call %Slot @t2_die_value(%Slot %v98, %Str %v100)
  call void @t2_drop(%Slot %v98)
  call void @t2_die_unwind_slot(%Slot %v101)
  call void @t2_drop(%Slot %v101)
  %v105 = call %Slot @t2_slot(i8 0, i64 0)
  call void @t2_dup(%Slot %v105)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v105
dead4:
  unreachable
else5:
  call void @t2_drop(%Slot %v11)
  br label %join6
join6:
  %v111 = load %Slot, %Slot* %v2
  call void @t2_dup(%Slot %v111)
  call void @t2_cell_give(%Slot* %v0, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v1, %Slot zeroinitializer)
  call void @t2_cell_give(%Slot* %v2, %Slot zeroinitializer)
  ret %Slot %v111
}

define internal %Slot @fi_Chalk_MOP_Class_new_w(%Array* %args) {
  %w = load i1, i1* @t2_want
  %r = call %Slot @fi_Chalk_MOP_Class_new(%Array* %args)
  %rn = call %Slot @t2_list_of(%Slot %r, i1 %w)
  ret %Slot %rn
}

