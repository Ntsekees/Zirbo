
// ================================================================== //

/*
 *  PEGJS INITIALIZATION CODE
 */

{
  var _g_zoi_delim;

  function _join(arg) {
    if (typeof(arg) == "string")
      return arg;
    else if (arg) {
      var ret = "";
      for (var v in arg) { if (arg[v]) ret += _join(arg[v]); }
      return ret;
    }
  }

  function _node_empty(label, arg) {
    var ret = [];
    if (label) ret.push(label);
    if (arg && typeof arg == "object" && typeof arg[0] == "string" && arg[0]) {
      ret.push( arg );
      return ret;
    }
    if (!arg)
    {
      return ret;
    }
    return _node_int(label, arg);
  }

  function _node_int(label, arg) {
    if (typeof arg == "string")
      return arg;
    if (!arg) arg = [];
    var ret = [];
    if (label) ret.push(label);
    for (var v in arg) {
      if (arg[v] && arg[v].length != 0)
        ret.push( _node_int( null, arg[v] ) );
    }
    return ret;
  }

  function _node2(label, arg1, arg2) {
    return [label].concat(_node_empty(arg1)).concat(_node_empty(arg2));
  }

  function _node(label, arg) {
    var _n = _node_empty(label, arg);
    return (_n.length == 1 && label) ? [] : _n;
  }
  var _node_nonempty = _node;

  // === Functions for faking left recursion === //

  function _flatten_node(a) {
    // Flatten nameless nodes
    // e.g. [Name1, [[Name2, X], [Name3, Y]]] --> [Name1, [Name2, X], [Name3, Y]]
    if (is_array(a)) {
      var i = 0;
      while (i < a.length) {
        if (!is_array(a[i])) i++;
        else if (a[i].length === 0) // Removing []s
          a = a.slice(0, i).concat(a.slice(i + 1));
        else if (is_array(a[i][0]))
          a = a.slice(0, i).concat(a[i], a.slice(i + 1));
        else i++;
      }
    }
    return a;
  }

  function _group_leftwise(arr) {
    if (!is_array(arr)) return [];
    else if (arr.length <= 2) return arr;
    else return [_group_leftwise(arr.slice(0, -1)), arr[arr.length - 1]];
  }

  // "_lg" for "Leftwise Grouping".
  function _node_lg(label, arg) {
    return _node(label, _group_leftwise(_flatten_node(arg)));
  }

  function _node_lg2(label, arg) {
    if (is_array(arg) && arg.length == 2)
      arg = arg[0].concat(arg[1]);
    return _node(label, _group_leftwise(arg));
  }

  // === ZOI functions === //

  function _assign_zoi_delim(w) {
    if (is_array(w)) w = join_expr(w);
    else if (!is_string(w)) throw "ERROR: ZOI word is of type " + typeof w;
    w = w.toLowerCase().replace(/,/gm,"").replace(/h/g, "'");
    _g_zoi_delim = w;
    return;
  }

  function _is_zoi_delim(w) {
    if (is_array(w)) w = join_expr(w);
    else if (!is_string(w)) throw "ERROR: ZOI word is of type " + typeof w;
    /* Keeping spaces in the parse tree seems to result in the absorbtion of
       spaces into the closing delimiter candidate, so we'll remove any space
       character from our input. */
    w = w.replace(/[.\t\n\r?!\u0020]/g, "");
    w = w.toLowerCase().replace(/,/gm,"").replace(/h/g, "'");
    return w === _g_zoi_delim;
  }
	
	// === Stack functions === //

  _g_stack = []

  function _push(x, id) {
	  console.log("⟐ TEST0 @" + id);
    if (is_array(x)) x = join_expr(x);
    else if (!is_string(x)) throw "Invalid argument type: " + typeof x;
    _g_stack[id].push(x);
    console.log("◈ "+JSON.stringify(_g_stack));
    return;
  }

  function _pop(id) {
    v = _g_stack[id].pop();
    console.log("◈ "+JSON.stringify(_g_stack));
    return v;
  }

  function _peek(id) {
	 if (_g_stack[id].length <= 0) return null;
    else return _g_stack[id][_g_stack[id].length - 1];
  }
	
	_g_last_pred_val = null;
	
	function _pop_eq(x, id) {
	 console.log("⟐ TEST2");
    if (is_array(x)) x = join_expr(x);
    else if (!is_string(x)) throw "Invalid argument type: " + typeof x;
    /* Keeping spaces in the parse tree seems to result in the absorbtion of
       spaces into the closing delimiter candidate, so we'll remove any space
       character from our input. */
    x = x.replace(/[.\t\n\r?!\u0020]/g, "");
		l = _g_stack[id].length;
		y = _peek(id);
		r = x === y;
		_g_last_pred_val = r;
		if (r) _pop(id);
    return r;
  }
	
	function _peek_eq(x, id) {
		console.log("⟐ TEST3");
    if (is_array(x)) x = join_expr(x);
    else if (!is_string(x)) throw "Invalid argument type: " + typeof x;
    /* Keeping spaces in the parse tree seems to result in the absorbtion of
       spaces into the closing delimiter candidate, so we'll remove any space
       character from our input. */
    x = x.replace(/[.\t\n\r?!\u0020]/g, "");
		l = _g_stack[id].length;
		y = _peek(id);
		r = x === y;
		_g_last_pred_val = r;
    return r;
  }

	// === MISC === //

  function join_expr(n) {
    if (!is_array(n) || n.length < 1) return "";
    var s = "";
    var i = is_array(n[0]) ? 0 : 1;
    while (i < n.length) {
      s += is_string(n[i]) ? n[i] : join_expr(n[i]);
      i++;
    }
    return s;
  }

  function is_string(v) {
    return Object.prototype.toString.call(v) === '[object String]';
  }

  function is_array(v) {
    return Object.prototype.toString.call(v) === '[object Array]';
  }
}

// ================================================================== //

text = expr:(intro_null NAI_core* text_part_2 (!gek joik_jek)? text_1? faho_core EOF?) {return _node("text", expr);}

intro_null = expr:(initial_spaces? su_core* intro_si_core) {return _node("intro_null", expr);}

text_part_2 = expr:((CMEVLA_core+ / indicators?) free*) {return _node("text_part_2", expr);}

//; intro_sa_core = SA_core+ / any_word_SA_handling !(ZEI_core SA_core) intro_sa_core
intro_si_core = expr:(si_core? SI_core*) {return _node("intro_si_core", expr);}
faho_core = expr:((FAhO_core dot_star)?) {return _node("faho_core", expr);}

text_1 = expr:(I_core (jek / joik)? (stag? BO_core)? free* text_1? / NIhO_core+ free* su_core* paragraphs? / paragraphs) {return _node("text_1", expr);}

paragraphs = expr:(paragraph? (NIhO_core+ free* su_core* paragraphs)?) {return _node("paragraphs", expr);}

paragraph = expr:((clause / fragment) (I_core !jek !joik !joik_jek free* (clause / fragment)?)*) {return _node("paragraph", expr);}

// BEGIN BETA: IAU
clause = expr:(clause_0 IAU_elidible free* terms?) {return _node("clause", expr);}

clause_0 = expr:(clause_1 / prenex clause) {return _node("clause_0", expr);}
// END BETA: IAU

clause_1 = expr:(clause_2 (I_core joik_jek clause_2?)*) {return _node("clause_1", expr);}

clause_2 = expr:(clause_3 (I_core (jek / joik)? stag? BO_core free* clause_2?)?) {return _node("clause_2", expr);}

clause_3 = expr:(sentence / tag? TUhE_core free* text_1 TUhU_elidible free*) {return _node("clause_3", expr);}

// BETA: NA sequence fragments
fragment = expr:(prenex / terms VAU_elidible free* / ek free* / gihek free* / quantifier / (NA_core !JA_core free*)+ / relative_cores / links / linkargs) {return _node("fragment", expr);}

prenex = expr:(terms ZOhU_core free*) {return _node("prenex", expr);}

//; sentence = (terms CU_core? free*)? bridi_tail / bridi_tail

// BETA: JACU, JE.I
sentence = expr:(terms? bridi_tail_t1 (joik_jek bridi_tail / joik_jek stag? KE_core free* bridi_tail KEhE_elidible free*)* (joik_jek I_core free* subclause)*) {return _node("sentence", expr);}
// sentence = expr:(((terms bridi_tail_sa*)? CU_elidible free*)? bridi_tail_sa* bridi_tail) {return _node("sentence", expr);}

// BETA: JACU
bridi_tail_t1 = expr:(bridi_tail_t2 (joik_jek stag? KE_core free* bridi_tail KEhE_elidible free*)?) {return _node("bridi_tail_t1", expr);}

// BETA: JACU
bridi_tail_t2 = expr:(bridi_tail (joik_jek stag? BO_core free* bridi_tail)?) {return _node("bridi_tail_t2", expr);}


sentence_sa = expr:(sentence_start (!sentence_start (sa_word / SA_core !sentence_start ) )* SA_core &text_1) {return _node("sentence_sa", expr);}

sentence_start = expr:(I_pre / NIhO_pre) {return _node("sentence_start", expr);}

subclause = expr:(sentence / prenex subclause) {return _node("subclause", expr);}

// BETA: JACU
bridi_tail = expr:(bridi_tail_1 ((gihek / joik_jek) stag? KE_core free* bridi_tail KEhE_elidible free* tail_terms)?) {return _node("bridi_tail", expr);}

bridi_tail_sa = expr:(bridi_tail_start (term / !bridi_tail_start (sa_word / SA_core !bridi_tail_start ) )* SA_core &bridi_tail) {return _node("bridi_tail_sa", expr);}

bridi_tail_start = expr:(ME_core / NUhA_core / FW_core / NU_core / NA_core !KU_core / NAhE_core !BO_core / selbri / tag bridi_tail_start / KE_core bridi_tail_start / bridi_tail) {return _node("bridi_tail_start", expr);}

// BETA: JACU
bridi_tail_1 = expr:(bridi_tail_2 ((gihek / joik_jek) !(stag? BO_core) !(stag? KE_core) free* bridi_tail_2 tail_terms)*) {return _node_lg2("bridi_tail_1", expr);}

// BETA: JACU
bridi_tail_2 = expr:(CU_elidible free* bridi_tail_3 ((gihek / joik_jek) stag? BO_core free* bridi_tail_2 tail_terms)?) {return _node("bridi_tail_2", expr);}

// BETA: JACU
bridi_tail_3 = expr:((terms CU_elidible)* selbri tail_terms / gek_sentence) {return _node("bridi_tail_3", expr);}

gek_sentence = expr:(gek subclause gik subclause tail_terms / tag* KE_core free* gek_sentence KEhE_elidible free* / NA_core free* gek_sentence) {return _node("gek_sentence", expr);}

tail_terms = expr:(terms? VAU_elidible free*) {return _node("tail_terms", expr);}

terms = expr:(terms_1+) {return _node("terms", expr);}

//; terms_1 = terms_2 (PEhE_core free* joik_jek terms_2)*

//; terms_2 = term (CEhE_core free* term)*

terms_1 = expr:(terms_2 (pehe_sa* PEhE_core free* joik_jek terms_2)*) {return _node("terms_1", expr);}

terms_2 = expr:(term (cehe_sa* CEhE_core free* nonabs_term)*) {return _node("terms_2", expr);}

pehe_sa = expr:(PEhE_core (!PEhE_core (sa_word / SA_core !PEhE_core))* SA_core) {return _node("pehe_sa", expr);}

cehe_sa = expr:(CEhE_core (!CEhE_core (sa_word / SA_core !CEhE_core))* SA_core) {return _node("cehe_sa", expr);}

//;term = sumti / ( !gek (tag / FA_core free*) (sumti / KU_elidible free*) ) / termset / NA_core KU_core free*

term = expr:(term_sa* term_1) {return _node("term", expr);}

// BEGIN BETA: TERM JA TERM
term_1 = expr:(term_2 (joik_ek !tag_bo_ke_bridi_tail term_2)*) {return _node("term_1", expr);}

tag_bo_ke_bridi_tail = expr:(stag (BO_core / KE_core) CU_elidible free* (selbri / gek_sentence)) {return _node("tag_bo_ke_bridi_tail", expr);}

term_2 = expr:(term_3 (joik_ek? stag? BO_core term_3)*) {return _node("term_2", expr);}

term_3 = expr:(sumti / tag_term / nontag_adverbial / termset) {return _node("term_3", expr);}

tag_term = expr:(!gek (tag !(!tag selbri) / FA_core free*) (sumti / KU_elidible free*)) {return _node("tag_term", expr);}

nonabs_term = expr:(term_sa* nonabs_term_1) {return _node("nonabs_term", expr);}

nonabs_term_1 = expr:(nonabs_term_2 (joik_ek !tag_bo_ke_bridi_tail term_2)*) {return _node("nonabs_term_1", expr);}

nonabs_term_2 = expr:(nonabs_term_3 (joik_ek? stag? BO_core term_3)*) {return _node("nonabs_term_2", expr);}

nonabs_term_3 = expr:(sumti / nonabs_tag_term / nontag_adverbial / termset) {return _node("nonabs_term_3", expr);}

nonabs_tag_term = expr:(!gek (tag !(!tag selbri) / FA_core free*) (sumti / KU_elidible free*)) {return _node("nonabs_tag_term", expr);}

// BETA: NOIhA, New-SOI
nontag_adverbial = expr:(NA_core free* KU_core free* / NOIhA_core free* sumti_tail SEhU_elidible free*) {return _node("nontag_adverbial", expr);}
// END BETA: TERM JA TERM

term_sa = expr:(term_start (!term_start (sa_word / SA_core !term_start ) )* SA_core &term_1) {return _node("term_sa", expr);}

term_start = expr:(term_1 / LA_core / LE_core / LI_core / LU_core / LAhE_core / quantifier term_start / gek sumti gik / FA_core / tag term_start) {return _node("term_start", expr);}

// BETA: KE-termset
termset = expr:(gek_termset / NUhI_core free* gek terms NUhU_elidible free* gik terms NUhU_elidible free* / NUhI_core free* terms NUhU_elidible free* / KE_core terms KEhE_elidible) {return _node("termset", expr);}

gek_termset = expr:(gek terms_gik_terms) {return _node("gek_termset", expr);}

terms_gik_terms = expr:(nonabs_term (gik / terms_gik_terms) nonabs_term) {return _node("terms_gik_terms", expr);}

// BETA: Enhanced VUhO
sumti = expr:(sumti_1 (VUhO_core free* (relative_cores (joik_ek sumti)?)?)?) {return _node("sumti", expr);}

sumti_1 = expr:(sumti_2 (joik_ek stag? KE_core free* sumti KEhE_elidible free*)?) {return _node("sumti_1", expr);}

sumti_2 = expr:(sumti_3 (joik_ek sumti_3)*) {return _node_lg2("sumti_2", expr);}

sumti_3 = expr:(sumti_4 (joik_ek stag? BO_core free* sumti_3)?) {return _node("sumti_3", expr);}

sumti_4 = expr:(sumti_5 / gek sumti gik sumti_4) {return _node("sumti_4", expr);}

sumti_5 = expr:(quantifier? sumti_6 relative_cores? / quantifier selbri KU_elidible free* relative_cores?) {return _node("sumti_5", expr);}

// BETA: NAhE+SUMTI, LAhE+TERM, ZOhOI, LOhOI
sumti_6 = expr:(ZO_core free* / ZOI_core free* / ZOhOI_core free* / LOhU_core free* / lerfu_string !MOI_core BOI_elidible free* / LU_core text LIhU_elidible free* / (LAhE_core free* / NAhE_core BO_core? free*) (relative_cores? sumti / term) LUhU_elidible free* / KOhA_core free* / LAI_phrase / (LA_core / LE_core) free* sumti_tail KU_elidible free* / li_core / LOhOI_core free* subclause KUhAU_core free*) {return _node("sumti_6", expr);}

LAI_phrase = expr:(BAhE_core* l a i !vowel spaces? (zifcmevla_phrase / vowel_final_opaque_name spaces?) free*) {return _node("LAI_phrase", expr);}

zifcmevla_phrase = expr:((zifcmevla spaces?)+) {return _node("zifcmevla_phrase", expr);}

li_core = expr:(LI_core free* mex LOhO_elidible free*) {return _node("li_core", expr);}

sumti_tail = expr:((sumti_6 relative_cores?)? sumti_tail_1 / relative_cores sumti_tail_1) {return _node("sumti_tail", expr);}

sumti_tail_1 = expr:(selbri relative_cores? / quantifier selbri relative_cores? / quantifier sumti) {return _node("sumti_tail_1", expr);}

// BETA: JAPOI
relative_cores = expr:(relative_core ((ZIhE_core / joik_jek) free* relative_core)* / gek relative_cores gik relative_cores) {return _node("relative_cores", expr);}

//; relative_core = GOI_core free* term GEhU_core? free* / NOI_core free* subclause KUhO_core? free*

relative_core = expr:(relative_core_sa* relative_core_1) {return _node("relative_core", expr);}

relative_core_sa = expr:(relative_core_start (!relative_core_start (sa_word / SA_core !relative_core_start ) )* SA_core &relative_core_1) {return _node("relative_core_sa", expr);}

relative_core_1 = expr:(GOI_core free* nonabs_term GEhU_elidible free* / NOI_core free* subclause KUhO_elidible free*) {return _node("relative_core_1", expr);}

relative_core_start = expr:(GOI_core / NOI_core) {return _node("relative_core_start", expr);}

selbri = expr:(tag? selbri_1) {return _node("selbri", expr);}

selbri_1 = expr:(selbri_2 / NA_core free* selbri) {return _node("selbri_1", expr);}

selbri_2 = expr:(selbri_3 (CO_core free* selbri_2)?) {return _node("selbri_2", expr);}

selbri_3 = expr:(selbri_4+) {return _node_lg("selbri_3", expr);}

selbri_4 = expr:(selbri_5 (jek selbri_5 / joik stag? KE_core free* selbri_3 KEhE_elidible free*)*) {return _node_lg2("selbri_4", expr);}

selbri_5 = expr:(selbri_6 (jek stag? BO_core free* selbri_5)?) {return _node("selbri_5", expr);}

selbri_6 = expr:(tanru_unit (BO_core free* selbri_6)? / NAhE_core? free* guhek selbri gik selbri_6) {return _node("selbri_6", expr);}

tanru_unit = expr:(tanru_unit_1 (CEI_core free* tanru_unit_1)*) {return _node("tanru_unit", expr);}

tanru_unit_1 = expr:(tanru_unit_2 linkargs?) {return _node("tanru_unit_1", expr);}

// ** zei is part of BRIVLA_core

// BETA: Bare MEX, NUhA+opeator, GOhOI, MEhOI
tanru_unit_2 = expr:(BRIVLA_core free* / GOhA_core RAhO_core? free* / KE_core free* selbri_3 KEhE_elidible free* / ME_core free* (sumti / lerfu_string) MEhU_elidible free* MOI_core? free* / mex MOI_core free* / NUhA_core free* operator / SE_core free* tanru_unit_2 / JAI_core free* tag? tanru_unit_2 / NAhE_core free* tanru_unit_2 / (FW_core / NU_core) NAI_core? free* (joik_jek (FW_core / NU_core) NAI_core? free*)* subclause KEI_elidible free* / GOhOI_core free* / MEhOI_core free*) {return _node("tanru_unit_2", expr);}

//; linkargs = BE_core free* term links? BEhO_core? free*

linkargs = expr:(linkargs_sa* linkargs_1) {return _node("linkargs", expr);}

linkargs_1 = expr:(BE_core free* nonabs_term links? BEhO_elidible free*) {return _node("linkargs_1", expr);}

linkargs_sa = expr:(linkargs_start (!linkargs_start (sa_word / SA_core !linkargs_start ) )* SA_core &linkargs_1) {return _node("linkargs_sa", expr);}

linkargs_start = expr:(BE_core) {return _node("linkargs_start", expr);}

//; links = BEI_core free* term links?

links = expr:(links_sa* links_1) {return _node("links", expr);}

links_1 = expr:(BEI_core free* nonabs_term links?) {return _node("links_1", expr);}

links_sa = expr:(links_start (!links_start (sa_word / SA_core !links_start ) )* SA_core &links_1) {return _node("links_sa", expr);}

links_start = expr:(BEI_core) {return _node("links_start", expr);}

// BEGIN BETA: MEX simplification
quantifier = expr:(!selbri !sumti_6 mex) {return _node("quantifier", expr);}

mex = expr:(mex_1 (operator mex_1)*) {return _node("mex", expr);}

mex_1 = expr:(mex_2 (operator stag? BO_core free* mex_1)?) {return _node("mex_1", expr);}

mex_2 = expr:(number BOI_elidible free* / lerfu_string BOI_elidible free* / VEI_core free* mex VEhO_elidible free* / NIhE_core free* selbri TEhU_elidible free* / MOhE_core sumti TEhU_elidible free* / gek mex gik mex_2 / (LAhE_core free* / NAhE_core free* BO_core? free*) mex LUhU_elidible free* / PEhO_core free* operator mex+ KUhE_elidible free* / FUhA_core rp_expression) {return _node("mex_2", expr);}

rp_expression = expr:(mex_1 (rp_expression operator)*) {return _node("rp_expression", expr);}

// END BETA: MEX simplification

operator = expr:(operator_sa* operator_0) {return _node("operator", expr);}

operator_0 = expr:(operator_1 (joik_jek operator_1 / joik stag? KE_core free* operator KEhE_elidible free*)*) {return _node("operator_0", expr);}

operator_sa = expr:(operator_start (!operator_start (sa_word / SA_core !operator_start) )* SA_core &operator_0) {return _node("operator_sa", expr);}

operator_start = expr:(guhek / KE_core / SE_core? NAhE_core / SE_core? MAhO_core / SE_core? VUhU_core) {return _node("operator_start", expr);}

// BETA: MEX simplification
operator_1 = expr:(guhek operator_1 gik operator_2 / operator_2 (jek / joik) stag? BO_core free* operator_1 / operator_2) {return _node("operator_1", expr);}

operator_2 = expr:(mex_operator / KE_core free* operator KEhE_elidible free*) {return _node("operator_2", expr);}

// BETA: MEX simplification
mex_operator = expr:(SE_core free* mex_operator / NAhE_core free* mex_operator / MAhO_core free* mex TEhU_elidible free* / NAhU_core free* selbri TEhU_elidible free* / VUhU_core free* / joik_jek free* / ek free*) {return _node("mex_operator", expr);}

//; operand = operand_1 (joik_ek stag? KE_core free* operand KEhE_core? free*)?

operand = expr:(operand_sa* operand_0) {return _node("operand", expr);}

operand_0 = expr:(operand_1 (joik_ek stag? KE_core free* operand KEhE_elidible free*)?) {return _node("operand_0", expr);}

operand_sa = expr:(operand_start (!operand_start (sa_word / SA_core !operand_start) )* SA_core &operand_0) {return _node("operand_sa", expr);}

operand_start = expr:(quantifier / lerfu_word / NIhE_core / MOhE_core / JOhI_core / gek / LAhE_core / NAhE_core) {return _node("operand_start", expr);}

operand_1 = expr:(operand_2 (joik_ek operand_2)*) {return _node("operand_1", expr);}

operand_2 = expr:(operand_3 (joik_ek stag? BO_core free* operand_2)?) {return _node("operand_2", expr);}

// BETA: NAhE+SUMTI
operand_3 = expr:(quantifier / lerfu_string !MOI_core BOI_elidible free* / NIhE_core free* selbri TEhU_elidible free* / MOhE_core free* sumti TEhU_elidible free* / JOhI_core free* mex_2+ TEhU_elidible free* / gek operand gik operand_3 / (LAhE_core free* / NAhE_core BO_core? free*) operand LUhU_elidible free*) {return _node("operand_3", expr);}

// BETA: MEX simplification
// FIXME: forethought mex not possible anymore without pe'o. BIhE_core isn't referenced anymore.
number = expr:((PA_core / (NIhE_core free* selbri TEhU_elidible free*) / (MOhE_core free* sumti TEhU_elidible free*)) (PA_core / (NIhE_core free* selbri TEhU_elidible free*) / (MOhE_core free* sumti TEhU_elidible free*))*) {return _node("number", expr);}

lerfu_string = expr:(lerfu_word (PA_core / lerfu_word)*) {return _node("lerfu_string", expr);}

// ** BU cores are part of BY_core
lerfu_word = expr:(BY_core / LAU_core lerfu_word / TEI_core lerfu_string FOI_core) {return _node("lerfu_word", expr);}

// ek <- NA_core? SE_core? A_core NAI_core?
ek = expr:(jek) {return _node("ek", expr);}

//; gihek = NA_core? SE_core? GIhA_core NAI_core?
gihek = expr:(gihek_sa* gihek_1) {return _node("gihek", expr);}

gihek_1 = expr:(NA_core? SE_core? GIhA_core NAI_core?) {return _node("gihek_1", expr);}

gihek_sa = expr:(gihek_1 (!gihek_1 (sa_word / SA_core !gihek_1 ) )* SA_core &gihek) {return _node("gihek_sa", expr);}

// BETA: NAhU included in jek
jek = expr:(NA_core? SE_core? (JA_core / NAhU_core free* selbri TEhU_elidible free*) NAI_core?) {return _node("jek", expr);}

joik = expr:(SE_core? JOI_core NAI_core? / interval / GAhO_core interval GAhO_core) {return _node("joik", expr);}

interval = expr:(SE_core? BIhI_core NAI_core?) {return _node("interval", expr);}

//; joik_ek = joik free* / ek free*
joik_ek = expr:(joik_ek_sa* joik_ek_1) {return _node("joik_ek", expr);}

// BETA: A/JA/JOI/VUhU Merger
joik_ek_1 = expr:(joik_jek) {return _node("joik_ek_1", expr);}

joik_ek_sa = expr:(joik_ek_1 (!joik_ek_1 (sa_word / SA_core !joik_ek_1 ) )* SA_core &joik_ek) {return _node("joik_ek_sa", expr);}

// BETA: A/JA/JOI/VUhU Merger
joik_jek = expr:(joik free* / ek free* / jek free* / VUhU_core free*) {return _node("joik_jek", expr);}

// BETA: gaJA
gek = expr:(gak SE_core? joik_jek / SE_core? (GA_core / GW_core free* selbri TEhU_elidible) free* / joik GI_core free* / stag gik) {return _node("gek", expr);}

// BETA: gaJA
gak = expr:(ga_core !gek free*) {return _node("gak", expr);}

// BETA: guJA
guhek = expr:(guk SE_core? joik_jek / SE_core? GUhA_core NAI_core? free*) {return _node("guhek", expr);}

// BETA: guJA
guk = expr:(gu_core !gek free*) {return _node("guk", expr);}

gik = expr:(GI_core NAI_core? free*) {return _node("gik", expr);}

tag = expr:(tense_modal (joik_jek tense_modal)*) {return _node("tag", expr);}

//stag = simple_tense_modal ((jek / joik) simple_tense_modal)*

// BETA: Tag simplification
stag = expr:(tense_modal (joik_jek tense_modal)*) {return _node("stag", expr);}

// BETA: Tag simplification (dependency: NAI ∈ indicator)
// FIXME: Cannot use bare MEX with ROI.
tense_modal = expr:(((NAhE_core? SE_core? (BAI_core / CAhA_core / CUhE_core / KI_core / ZI_core / PU_core / VA_core / MOhI_core? FAhA_core / ZEhA_core / VEhA_core / VIhA_core / FEhE_core? (VEI_core free* mex VEhO_elidible free* / number) ROI_core / FEhE_core? TAhE_core / FEhE_core? ZAhO_core / FIhO_core free* selbri FEhU_elidible free* / FA_core) free*)+)) {return _node("tense_modal", expr);}

// BETA: Bare MEX, LOhAI, Removal of Old-SOI
free = expr:(SEI_core free* (terms CU_elidible free*)? selbri SEhU_elidible / vocative relative_cores? selbri relative_cores? DOhU_elidible / vocative sumti? DOhU_elidible / mex_2 MAI_core free* / TO_core text TOI_elidible / xi_core / LOhAI_core) {return _node("free", expr);}

// BETA: Bare MEX
xi_core = expr:(XI_core free* mex_2 / XI_core free* VEI_core free* mex VEhO_elidible) {return _node("xi_core", expr);}

vocative = expr:((COI_core NAI_core?)+ DOI_core / (COI_core NAI_core?) (COI_core NAI_core?)* / DOI_core) {return _node("vocative", expr);}

indicators = expr:(FUhE_core? indicator+) {return _node("indicators", expr);}

// BETA: NAI ∈ indicator
indicator = expr:(((UI_core / CAI_core) NAI_core? / NAI_core / DAhO_core / FUhO_core) !BU_core) {return _node("indicator", expr);}


// ****************
// Magic Words
// ****************

zei_core = expr:(pre_core zei_core_no_pre) {return _node("zei_core", expr);}
zei_core_no_pre = expr:(pre_zei_bu (zei_tail? BU_core+)* zei_tail post_core) {return _node_lg("zei_core_no_pre", expr);}
// zei_core_no_SA = pre_zei_bu_no_SA (zei_tail? bu_tail)* zei_tail

bu_core = expr:(pre_core bu_core_no_pre) {return _node("bu_core", expr);}
bu_core_no_pre = expr:(pre_zei_bu (BU_core* zei_tail)* BU_core+ post_core) {return _node_lg("bu_core_no_pre", expr);}
// bu_core_no_SA = pre_zei_bu_no_SA (bu_tail? zei_tail)* bu_tail

zei_tail = expr:((ZEI_core any_word)+) {return _node("zei_tail", expr);}
bu_tail = expr:(BU_core+) {return _node("bu_tail", expr);} // Obsolete: please use BU_core+ instead for allowing later left-grouping faking.

pre_zei_bu = expr:(!ZOI_start !BU_core !ZEI_core !SI_core !SA_core !SU_core !FAhO_core any_word_SA_handling si_core?) {return _node("pre_zei_bu", expr);}
// LOhU_pre / ZO_pre / ZOI_pre / !ZEI_core !BU_core !FAhO_core !SI_core !SA_core !SU_core any_word_SA_handling si_core?
// pre_zei_bu_no_SA = LOhU_pre / ZO_pre / ZOI_pre / !ZEI_core !BU_core !FAhO_core !SI_core !SA_core !SU_core any_word si_core?

dot_star = expr:(.*) {return ["dot_star", _join(expr)];}

// __ General Morphology Issues
//
// 1.  Spaces (including '.y') and UI are eaten *after* a word.
//
// 3.  BAhE is eaten *before* a word.

// Handling of what can go after a cmavo
post_core = expr:(spaces? si_core? !ZEI_core !BU_core indicators*) {return _node("post_core", expr);}

pre_core = expr:(BAhE_core*) {return _node_lg("pre_core", expr);}

//any_word_SA_handling = BRIVLA_pre / known_cmavo_SA / !known_cmavo_pre CMAVO_pre / CMEVLA_pre
any_word_SA_handling = expr:(BRIVLA_pre / known_cmavo_SA / CMAVO_pre / CMEVLA_pre) {return _node("any_word_SA_handling", expr);}

known_cmavo_SA = expr:(BAI_pre / BAhE_pre / BE_pre / BEI_pre / BEhO_pre / BIhE_pre / BIhI_pre / BO_pre / BOI_pre / BU_pre / BY_pre / CAI_pre / CAhA_pre / CEI_pre / CEhE_pre / CO_pre / COI_pre / CU_pre / CUhE_pre / DAhO_pre / DOI_pre / DOhU_pre / FA_pre / FAhA_pre / FEhE_pre / FEhU_pre / FIhO_pre / FOI_pre / FUhA_pre / FUhE_pre / FUhO_pre / GA_pre / GAhO_pre / GEhU_pre / GI_pre / GIhA_pre / GOI_pre / GOhA_pre / GUhA_pre / I_pre / JA_pre / JAI_pre / JOI_pre / JOhI_pre / KE_pre / KEI_pre / KEhE_pre / KI_pre / KOhA_pre / KU_pre / KUhE_pre / KUhO_pre / LA_pre / LAU_pre / LAhE_pre / LE_pre / LEhU_pre / LI_pre / LIhU_pre / LOhO_pre / LOhU_pre / LU_pre / LUhU_pre / MAI_pre / MAhO_pre / ME_pre / MEhU_pre / MOI_pre / MOhE_pre / MOhI_pre / NA_pre / NAI_pre / NAhE_pre / NAhU_pre / NIhE_pre / NIhO_pre / NOI_pre / NU_pre / NUhA_pre / NUhI_pre / NUhU_pre / PA_pre / PEhE_pre / PEhO_pre / PU_pre / RAhO_pre / ROI_pre / SA_pre / SE_pre / SEI_pre / SEhU_pre / SI_core / SU_pre / TAhE_pre / TEI_pre / TEhU_pre / TO_pre / TOI_pre / TUhE_pre / TUhU_pre / UI_pre / VA_pre / VAU_pre / VEI_pre / VEhA_pre / VEhO_pre / VIhA_pre / VUhO_pre / VUhU_pre / XI_pre / ZAhO_pre / ZEI_pre / ZEhA_pre / ZI_pre / ZIhE_pre / ZO_pre / ZOI_pre / ZOhU_pre) {return _node("known_cmavo_SA", expr);}

// Handling of spaces and things like spaces.
// ___ SPACE ___
// Do *NOT* delete the line above!

// SU cores
su_core = expr:((erasable_core / su_word)* SU_core) {return _node("su_core", expr);}

// Handling of SI and interactions with zo and lo'u...le'u

si_core = expr:(((erasable_core / si_word / SA_core) si_core? SI_core)+) {return _node("si_core", expr);}

erasable_core = expr:(bu_core_no_pre !ZEI_core !BU_core / zei_core_no_pre !ZEI_core !BU_core) {return _node("erasable_core", expr);}

sa_word = expr:(pre_zei_bu) {return _node("sa_word", expr);}

si_word = expr:(pre_zei_bu) {return _node("si_word", expr);}

su_word = expr:(!ZOI_start !NIhO_core !LU_core !TUhE_core !TO_core !SU_core !FAhO_core any_word_SA_handling) {return _node("su_word", expr);}


// ___ ELIDIBLE TERMINATORS ___

// BETA: IAU
BEhO_elidible = expr:(BEhO_core?) {return (expr === "" || !expr) ? ["BEhO"] : _node_empty("BEhO_elidible", expr);}
BOI_elidible = expr:(BOI_core?) {return (expr === "" || !expr) ? ["BOI"] : _node_empty("BOI_elidible", expr);}
CU_elidible = expr:(CU_core?) {return (expr === "" || !expr) ? ["CU"] : _node_empty("CU_elidible", expr);}
DOhU_elidible = expr:(DOhU_core?) {return (expr === "" || !expr) ? ["DOhU"] : _node_empty("DOhU_elidible", expr);}
FEhU_elidible = expr:(FEhU_core?) {return (expr === "" || !expr) ? ["FEhU"] : _node_empty("FEhU_elidible", expr);}
// FOI and FUhO are never elidible
GEhU_elidible = expr:(GEhU_core?) {return (expr === "" || !expr) ? ["GEhU"] : _node_empty("GEhU_elidible", expr);}
IAU_elidible = expr:(IAU_core?) {return (expr === "" || !expr) ? ["IAU"] : _node_empty("IAU_elidible", expr);}
KEI_elidible = expr:(KEI_core?) {return (expr === "" || !expr) ? ["KEI"] : _node_empty("KEI_elidible", expr);}
KEhE_elidible = expr:(KEhE_core?) {return (expr === "" || !expr) ? ["KEhE"] : _node_empty("KEhE_elidible", expr);}
KU_elidible = expr:(KU_core?) {return (expr === "" || !expr) ? ["KU"] : _node_empty("KU_elidible", expr);}
KUhE_elidible = expr:(KUhE_core?) {return (expr === "" || !expr) ? ["KUhE"] : _node_empty("KUhE_elidible", expr);}
KUhO_elidible = expr:(KUhO_core?) {return (expr === "" || !expr) ? ["KUhO"] : _node_empty("KUhO_elidible", expr);}
// LEhU is never elidible
LIhU_elidible = expr:(LIhU_core?) {return (expr === "" || !expr) ? ["LIhU"] : _node_empty("LIhU_elidible", expr);}
LOhO_elidible = expr:(LOhO_core?) {return (expr === "" || !expr) ? ["LOhO"] : _node_empty("LOhO_elidible", expr);}
LUhU_elidible = expr:(LUhU_core?) {return (expr === "" || !expr) ? ["LUhU"] : _node_empty("LUhU_elidible", expr);}
MEhU_elidible = expr:(MEhU_core?) {return (expr === "" || !expr) ? ["MEhU"] : _node_empty("MEhU_elidible", expr);}
NUhU_elidible = expr:(NUhU_core?) {return (expr === "" || !expr) ? ["NUhU"] : _node_empty("NUhU_elidible", expr);}
SEhU_elidible = expr:(SEhU_core?) {return (expr === "" || !expr) ? ["SEhU"] : _node_empty("SEhU_elidible", expr);}
TEhU_elidible = expr:(TEhU_core?) {return (expr === "" || !expr) ? ["TEhU"] : _node_empty("TEhU_elidible", expr);}
TOI_elidible = expr:(TOI_core?) {return (expr === "" || !expr) ? ["TOI"] : _node_empty("TOI_elidible", expr);}
TUhU_elidible = expr:(TUhU_core?) {return (expr === "" || !expr) ? ["TUhU"] : _node_empty("TUhU_elidible", expr);}
VAU_elidible = expr:(VAU_core?) {return (expr === "" || !expr) ? ["VAU"] : _node_empty("VAU_elidible", expr);}
VEhO_elidible = expr:(VEhO_core?) {return (expr === "" || !expr) ? ["VEhO"] : _node_empty("VEhO_elidible", expr);}


// ___ SELMAHO ___
// Do *NOT* delete the line above!

BRIVLA_core = expr:(BRIVLA_pre BRIVLA_post / zei_core) {return _node("BRIVLA_core", expr);}
BRIVLA_pre = expr:(pre_core BRIVLA spaces?) {return _node("BRIVLA_pre", expr);}
BRIVLA_post = expr:(post_core) {return _node("BRIVLA_post", expr);}

CMEVLA_core = expr:(CMEVLA_pre CMEVLA_post) {return _node("CMEVLA_core", expr);}
CMEVLA_pre = expr:(pre_core CMEVLA spaces?) {return _node("CMEVLA_pre", expr);}
CMEVLA_post = expr:(post_core) {return _node("CMEVLA_post", expr);}

CMAVO_core = expr:(CMAVO_pre CMAVO_post) {return _node("CMAVO_core", expr);}
CMAVO_pre = expr:(pre_core CMAVO spaces?) {return _node("CMAVO_pre", expr);}
CMAVO_post = expr:(post_core) {return _node("CMAVO_post", expr);}

//         eks; basic afterthought logical connectives
// A_core <- A_pre A_post
// A_pre <- pre_core A spaces?
// A_post <- post_core

//         modal operators
BAI_core = expr:(BAI_pre BAI_post) {return _node("BAI_core", expr);}
BAI_pre = expr:(pre_core BAI spaces?) {return _node("BAI_pre", expr);}
BAI_post = expr:(post_core) {return _node("BAI_post", expr);}

//         next word intensifier
BAhE_core = expr:(BAhE_pre BAhE_post) {return _node("BAhE_core", expr);}
BAhE_pre = expr:(BAhE spaces?) {return _node("BAhE_pre", expr);}
BAhE_post = expr:(si_core? !ZEI_core !BU_core) {return _node("BAhE_post", expr);}

//         sumti link to attach sumti to a selbri
BE_core = expr:(BE_pre BE_post) {return _node("BE_core", expr);}
BE_pre = expr:(pre_core BE spaces?) {return _node("BE_pre", expr);}
BE_post = expr:(post_core) {return _node("BE_post", expr);}

//         multiple sumti separator between BE, BEI
BEI_core = expr:(BEI_pre BEI_post) {return _node("BEI_core", expr);}
BEI_pre = expr:(pre_core BEI spaces?) {return _node("BEI_pre", expr);}
BEI_post = expr:(post_core) {return _node("BEI_post", expr);}

//         terminates BEBEI specified descriptors
BEhO_core = expr:(BEhO_pre BEhO_post) {return _node("BEhO_core", expr);}
BEhO_pre = expr:(pre_core BEhO spaces?) {return _node("BEhO_pre", expr);}
BEhO_post = expr:(post_core) {return _node("BEhO_post", expr);}

//         prefix for high_priority MEX operator
BIhE_core = expr:(BIhE_pre BIhE_post) {return _node("BIhE_core", expr);}
BIhE_pre = expr:(pre_core BIhE spaces?) {return _node("BIhE_pre", expr);}
BIhE_post = expr:(post_core) {return _node("BIhE_post", expr);}

//         interval component of JOI
BIhI_core = expr:(BIhI_pre BIhI_post) {return _node("BIhI_core", expr);}
BIhI_pre = expr:(pre_core BIhI spaces?) {return _node("BIhI_pre", expr);}
BIhI_post = expr:(post_core) {return _node("BIhI_post", expr);}

//         joins two units with shortest scope
BO_core = expr:(BO_pre BO_post) {return _node("BO_core", expr);}
BO_pre = expr:(pre_core BO spaces?) {return _node("BO_pre", expr);}
BO_post = expr:(post_core) {return _node("BO_post", expr);}

//         number or lerfu_string terminator
BOI_core = expr:(BOI_pre BOI_post) {return _node("BOI_core", expr);}
BOI_pre = expr:(pre_core BOI spaces?) {return _node("BOI_pre", expr);}
BOI_post = expr:(post_core) {return _node("BOI_post", expr);}

//         turns any word into a BY lerfu word
BU_core = expr:(BU_pre BU_post) {return _node("BU_core", expr);}
BU_pre = expr:(pre_core BU spaces?) {return _node("BU_pre", expr);}
BU_post = expr:(spaces?) {return _node("BU_post", expr);}

//         individual lerfu words
BY_core = expr:(BY_pre BY_post / bu_core) {return _node("BY_core", expr);}
BY_pre = expr:(pre_core BY spaces?) {return _node("BY_pre", expr);}
BY_post = expr:(post_core) {return _node("BY_post", expr);}

//         echo-resumptive head
BW_core = expr:(BW_pre BW_post / bu_core) {return _node("BW_core", expr);}
BW_pre = expr:(pre_core BW spaces?) {return _node("BW_pre", expr);}
BW_post = expr:(post_core) {return _node("BW_post", expr);}

//         specifies actualitypotentiality of tense
CAhA_core = expr:(CAhA_pre CAhA_post) {return _node("CAhA_core", expr);}
CAhA_pre = expr:(pre_core CAhA spaces?) {return _node("CAhA_pre", expr);}
CAhA_post = expr:(post_core) {return _node("CAhA_post", expr);}

//         afterthought intensity marker
CAI_core = expr:(CAI_pre CAI_post) {return _node("CAI_core", expr);}
CAI_pre = expr:(pre_core CAI spaces?) {return _node("CAI_pre", expr);}
CAI_post = expr:(post_core) {return _node("CAI_post", expr);}

//         pro_bridi assignment operator
CEI_core = expr:(CEI_pre CEI_post) {return _node("CEI_core", expr);}
CEI_pre = expr:(pre_core CEI spaces?) {return _node("CEI_pre", expr);}
CEI_post = expr:(post_core) {return _node("CEI_post", expr);}

//         afterthought term list connective
CEhE_core = expr:(CEhE_pre CEhE_post) {return _node("CEhE_core", expr);}
CEhE_pre = expr:(pre_core CEhE spaces?) {return _node("CEhE_pre", expr);}
CEhE_post = expr:(post_core) {return _node("CEhE_post", expr);}

//         names; require consonant end, then pause no

//                                    LA or DOI selma'o embedded, pause before if

//                                    vowel initial and preceded by a vowel

//         tanru inversion
CO_core = expr:(CO_pre CO_post) {return _node("CO_core", expr);}
CO_pre = expr:(pre_core CO spaces?) {return _node("CO_pre", expr);}
CO_post = expr:(post_core) {return _node("CO_post", expr);}

COI_core = expr:(COI_pre COI_post) {return _node("COI_core", expr);}
COI_pre = expr:(pre_core COI spaces?) {return _node("COI_pre", expr);}
COI_post = expr:(post_core) {return _node("COI_post", expr);}

//         vocative marker permitted inside names; must

//                                    always be followed by pause or DOI

//         separator between head sumti and selbri
CU_core = expr:(CU_pre CU_post) {return _node("CU_core", expr);}
CU_pre = expr:(pre_core CU spaces?) {return _node("CU_pre", expr);}
CU_post = expr:(post_core) {return _node("CU_post", expr);}

//         tensemodal question
CUhE_core = expr:(CUhE_pre CUhE_post) {return _node("CUhE_core", expr);}
CUhE_pre = expr:(pre_core CUhE spaces?) {return _node("CUhE_pre", expr);}
CUhE_post = expr:(post_core) {return _node("CUhE_post", expr);}


//         cancel anaphoracataphora assignments
DAhO_core = expr:(DAhO_pre DAhO_post) {return _node("DAhO_core", expr);}
DAhO_pre = expr:(pre_core DAhO spaces?) {return _node("DAhO_pre", expr);}
DAhO_post = expr:(post_core) {return _node("DAhO_post", expr);}

//         vocative marker
DOI_core = expr:(DOI_pre DOI_post) {return _node("DOI_core", expr);}
DOI_pre = expr:(pre_core DOI spaces?) {return _node("DOI_pre", expr);}
DOI_post = expr:(post_core) {return _node("DOI_post", expr);}

//         terminator for DOI_marked vocatives
DOhU_core = expr:(DOhU_pre DOhU_post) {return _node("DOhU_core", expr);}
DOhU_pre = expr:(pre_core DOhU spaces?) {return _node("DOhU_pre", expr);}
DOhU_post = expr:(post_core) {return _node("DOhU_post", expr);}

//         modifier head generic case tag
FA_core = expr:(FA_pre FA_post) {return _node("FA_core", expr);}
FA_pre = expr:(pre_core FA spaces?) {return _node("FA_pre", expr);}
FA_post = expr:(post_core) {return _node("FA_post", expr);}

//         superdirections in space
FAhA_core = expr:(FAhA_pre FAhA_post) {return _node("FAhA_core", expr);}
FAhA_pre = expr:(pre_core FAhA spaces?) {return _node("FAhA_pre", expr);}
FAhA_post = expr:(post_core) {return _node("FAhA_post", expr);}


//         normally elided 'done pause' to indicate end
//                                    of utterance string

FAhO_core = expr:(pre_core FAhO spaces?) {return _node("FAhO_core", expr);}

//         space interval mod flag
FEhE_core = expr:(FEhE_pre FEhE_post) {return _node("FEhE_core", expr);}
FEhE_pre = expr:(pre_core FEhE spaces?) {return _node("FEhE_pre", expr);}
FEhE_post = expr:(post_core) {return _node("FEhE_post", expr);}

//         ends bridi to modal conversion
FEhU_core = expr:(FEhU_pre FEhU_post) {return _node("FEhU_core", expr);}
FEhU_pre = expr:(pre_core FEhU spaces?) {return _node("FEhU_pre", expr);}
FEhU_post = expr:(post_core) {return _node("FEhU_post", expr);}

//         marks bridi to modal conversion
FIhO_core = expr:(FIhO_pre FIhO_post) {return _node("FIhO_core", expr);}
FIhO_pre = expr:(pre_core FIhO spaces?) {return _node("FIhO_pre", expr);}
FIhO_post = expr:(post_core) {return _node("FIhO_post", expr);}

//         end compound lerfu
FOI_core = expr:(FOI_pre FOI_post) {return _node("FOI_core", expr);}
FOI_pre = expr:(pre_core FOI spaces?) {return _node("FOI_pre", expr);}
FOI_post = expr:(post_core) {return _node("FOI_post", expr);}

//         reverse Polish flag
FUhA_core = expr:(FUhA_pre FUhA_post) {return _node("FUhA_core", expr);}
FUhA_pre = expr:(pre_core FUhA spaces?) {return _node("FUhA_pre", expr);}
FUhA_post = expr:(post_core) {return _node("FUhA_post", expr);}

//         open long scope for indicator
FUhE_core = expr:(FUhE_pre FUhE_post) {return _node("FUhE_core", expr);}
FUhE_pre = expr:(pre_core FUhE spaces?) {return _node("FUhE_pre", expr);}
FUhE_post = expr:(!BU_core spaces? !ZEI_core !BU_core) {return _node("FUhE_post", expr);}

//         close long scope for indicator
FUhO_core = expr:(FUhO_pre FUhO_post) {return _node("FUhO_core", expr);}
FUhO_pre = expr:(pre_core FUhO spaces?) {return _node("FUhO_pre", expr);}
FUhO_post = expr:(post_core) {return _node("FUhO_post", expr);}


//         geks; forethought logical connectives
GA_core = expr:(GA_pre GA_post) {return _node("GA_core", expr);}
GA_pre = expr:(pre_core GA spaces?) {return _node("GA_pre", expr);}
GA_post = expr:(post_core) {return _node("GA_post", expr);}

//         openclosed interval markers for BIhI
GAhO_core = expr:(GAhO_pre GAhO_post) {return _node("GAhO_core", expr);}
GAhO_pre = expr:(pre_core GAhO spaces?) {return _node("GAhO_pre", expr);}
GAhO_post = expr:(post_core) {return _node("GAhO_post", expr);}

//         marker ending GOI relative clauses
GEhU_core = expr:(GEhU_pre GEhU_post) {return _node("GEhU_core", expr);}
GEhU_pre = expr:(pre_core GEhU spaces?) {return _node("GEhU_pre", expr);}
GEhU_post = expr:(post_core) {return _node("GEhU_post", expr);}

//         forethought medial marker
GI_core = expr:(GI_pre GI_post) {return _node("GI_core", expr);}
GI_pre = expr:(pre_core GI spaces?) {return _node("GI_pre", expr);}
GI_post = expr:(post_core) {return _node("GI_post", expr);}

//         logical connectives for bridi_tails
GIhA_core = expr:(GIhA_pre GIhA_post) {return _node("GIhA_core", expr);}
GIhA_pre = expr:(pre_core GIhA spaces?) {return _node("GIhA_pre", expr);}
GIhA_post = expr:(post_core) {return _node("GIhA_post", expr);}

//         attaches a sumti modifier to a sumti
GOI_core = expr:(GOI_pre GOI_post) {return _node("GOI_core", expr);}
GOI_pre = expr:(pre_core GOI spaces?) {return _node("GOI_pre", expr);}
GOI_post = expr:(post_core) {return _node("GOI_post", expr);}

//         pro_bridi
GOhA_core = expr:(GOhA_pre GOhA_post) {return _node("GOhA_core", expr);}
GOhA_pre = expr:(pre_core GOhA spaces?) {return _node("GOhA_pre", expr);}
GOhA_post = expr:(post_core) {return _node("GOhA_post", expr);}

//         GEK for tanru units, corresponds to JEKs
GUhA_core = expr:(GUhA_pre GUhA_post) {return _node("GUhA_core", expr);}
GUhA_pre = expr:(pre_core GUhA spaces?) {return _node("GUhA_pre", expr);}
GUhA_post = expr:(post_core) {return _node("GUhA_post", expr);}

GW_core = expr:(GW_pre GW_post) {return _node("GW_core", expr);}
GW_pre = expr:(pre_core GW spaces?) {return _node("GW_pre", expr);}
GW_post = expr:(post_core) {return _node("GW_post", expr);}


//         sentence link
I_core = expr:(sentence_sa* I_pre I_post) {return _node("I_core", expr);}
I_pre = expr:(pre_core I spaces?) {return _node("I_pre", expr);}
I_post = expr:(post_core) {return _node("I_post", expr);}

//         jeks; logical connectives within tanru
JA_core = expr:(JA_pre JA_post) {return _node("JA_core", expr);}
JA_pre = expr:(pre_core JA spaces?) {return _node("JA_pre", expr);}
JA_post = expr:(post_core) {return _node("JA_post", expr);}

//         modal conversion flag
JAI_core = expr:(JAI_pre JAI_post) {return _node("JAI_core", expr);}
JAI_pre = expr:(pre_core JAI spaces?) {return _node("JAI_pre", expr);}
JAI_post = expr:(post_core) {return _node("JAI_post", expr);}

//         flags an array operand
JOhI_core = expr:(JOhI_pre JOhI_post) {return _node("JOhI_core", expr);}
JOhI_pre = expr:(pre_core JOhI spaces?) {return _node("JOhI_pre", expr);}
JOhI_post = expr:(post_core) {return _node("JOhI_post", expr);}

//         non_logical connectives
JOI_core = expr:(JOI_pre JOI_post) {return _node("JOI_core", expr);}
JOI_pre = expr:(pre_core JOI spaces?) {return _node("JOI_pre", expr);}
JOI_post = expr:(post_core) {return _node("JOI_post", expr);}

//         left long scope marker
KE_core = expr:(KE_pre KE_post) {return _node("KE_core", expr);}
KE_pre = expr:(pre_core KE spaces?) {return _node("KE_pre", expr);}
KE_post = expr:(post_core) {return _node("KE_post", expr);}

//         right terminator for KE groups
KEhE_core = expr:(KEhE_pre KEhE_post) {return _node("KEhE_core", expr);}
KEhE_pre = expr:(pre_core KEhE spaces?) {return _node("KEhE_pre", expr);}
KEhE_post = expr:(post_core) {return _node("KEhE_post", expr);}

//         right terminator, NU abstractions
KEI_core = expr:(KEI_pre KEI_post) {return _node("KEI_core", expr);}
KEI_pre = expr:(pre_core KEI spaces?) {return _node("KEI_pre", expr);}
KEI_post = expr:(post_core) {return _node("KEI_post", expr);}
KEI_no_SA_handling = expr:(pre_core KEI post_core) {return _node("KEI_no_SA_handling", expr);}

//         multiple utterance scope for tenses
KI_core = expr:(KI_pre KI_post) {return _node("KI_core", expr);}
KI_pre = expr:(pre_core KI spaces?) {return _node("KI_pre", expr);}
KI_post = expr:(post_core) {return _node("KI_post", expr);}

//         sumti anaphora
KOhA_core = expr:(KOhA_pre KOhA_post) {return _node("KOhA_core", expr);}
KOhA_pre = expr:(pre_core KOhA spaces?) {return _node("KOhA_pre", expr);}
KOhA_post = expr:(post_core) {return _node("KOhA_post", expr);}

//         right terminator for descriptions, etc.
KU_core = expr:(KU_pre KU_post) {return _node("KU_core", expr);}
KU_pre = expr:(pre_core KU spaces?) {return _node("KU_pre", expr);}
KU_post = expr:(post_core) {return _node("KU_post", expr);}

//         MEX forethought delimiter
KUhE_core = expr:(KUhE_pre KUhE_post) {return _node("KUhE_core", expr);}
KUhE_pre = expr:(pre_core KUhE spaces?) {return _node("KUhE_pre", expr);}
KUhE_post = expr:(post_core) {return _node("KUhE_post", expr);}

//         right terminator, NOI relative clauses
KUhO_core = expr:(KUhO_pre KUhO_post) {return _node("KUhO_core", expr);}
KUhO_pre = expr:(pre_core KUhO spaces?) {return _node("KUhO_pre", expr);}
KUhO_post = expr:(post_core) {return _node("KUhO_post", expr);}

//         native name descriptors
LA_core = expr:(LA_pre LA_post) {return _node("LA_core", expr);}
LA_pre = expr:(pre_core LA spaces?) {return _node("LA_pre", expr);}
LA_post = expr:(post_core) {return _node("LA_post", expr);}

//         foreing name descriptors
LAI_core = expr:(LAI_pre) {return _node("LAI_core", expr);}
LAI_pre = expr:(pre_core LAI spaces?) {return _node("LAI_pre", expr);}

//         lerfu prefixes
LAU_core = expr:(LAU_pre LAU_post) {return _node("LAU_core", expr);}
LAU_pre = expr:(pre_core LAU spaces?) {return _node("LAU_pre", expr);}
LAU_post = expr:(post_core) {return _node("LAU_post", expr);}
// LAU_no_SA_handling = pre_core LAU post_core

//         sumti qualifiers
LAhE_core = expr:(LAhE_pre LAhE_post) {return _node("LAhE_core", expr);}
LAhE_pre = expr:(pre_core LAhE spaces?) {return _node("LAhE_pre", expr);}
LAhE_post = expr:(post_core) {return _node("LAhE_post", expr);}

//         sumti descriptors
LE_core = expr:(LE_pre LE_post) {return _node("LE_core", expr);}
LE_pre = expr:(pre_core LE spaces?) {return _node("LE_pre", expr);}
LE_post = expr:(post_core) {return _node("LE_post", expr);}

//         possibly ungrammatical text right quote
LEhU_core = expr:(LEhU_pre LEhU_post) {return _node("LEhU_core", expr);}
LEhU_pre = expr:(pre_core LEhU spaces?) {return _node("LEhU_pre", expr);}
LEhU_post = expr:(spaces?) {return _node("LEhU_post", expr);}

//         convert number to sumti
LI_core = expr:(LI_pre LI_post) {return _node("LI_core", expr);}
LI_pre = expr:(pre_core LI spaces?) {return _node("LI_pre", expr);}
LI_post = expr:(post_core) {return _node("LI_post", expr);}

//         grammatical text right quote
LIhU_core = expr:(LIhU_pre LIhU_post) {return _node("LIhU_core", expr);}
LIhU_pre = expr:(pre_core LIhU spaces?) {return _node("LIhU_pre", expr);}
LIhU_post = expr:(post_core) {return _node("LIhU_post", expr);}

//         elidable terminator for LI
LOhO_core = expr:(LOhO_pre LOhO_post) {return _node("LOhO_core", expr);}
LOhO_pre = expr:(pre_core LOhO spaces?) {return _node("LOhO_pre", expr);}
LOhO_post = expr:(post_core) {return _node("LOhO_post", expr);}

//         possibly ungrammatical text left quote
LOhU_core = expr:(LOhU_pre LOhU_post) {return _node("LOhU_core", expr);}
LOhU_pre = expr:(pre_core LOhU spaces? (!LEhU any_word)* LEhU_core spaces?) {return _node("LOhU_pre", expr);}
LOhU_post = expr:(post_core) {return _node("LOhU_post", expr);}

//         grammatical text left quote
LU_core = expr:(LU_pre LU_post) {return _node("LU_core", expr);}
LU_pre = expr:(pre_core LU spaces?) {return _node("LU_pre", expr);}
LU_post = expr:(spaces? si_core? !ZEI_core !BU_core) {return _node("LU_post", expr);}
// LU_post isn't post_core for avoiding indicators to attach to LU in the parse tree.
// LU_no_SA_handling = pre_core LU post_core

//         LAhE close delimiter
LUhU_core = expr:(LUhU_pre LUhU_post) {return _node("LUhU_core", expr);}
LUhU_pre = expr:(pre_core LUhU spaces?) {return _node("LUhU_pre", expr);}
LUhU_post = expr:(post_core) {return _node("LUhU_post", expr);}


//         change MEX expressions to MEX operators
MAhO_core = expr:(MAhO_pre MAhO_post) {return _node("MAhO_core", expr);}
MAhO_pre = expr:(pre_core MAhO spaces?) {return _node("MAhO_pre", expr);}
MAhO_post = expr:(post_core) {return _node("MAhO_post", expr);}

//         change numbers to utterance ordinals
MAI_core = expr:(MAI_pre MAI_post) {return _node("MAI_core", expr);}
MAI_pre = expr:(pre_core MAI spaces?) {return _node("MAI_pre", expr);}
MAI_post = expr:(post_core) {return _node("MAI_post", expr);}

//         converts a sumti into a tanru_unit
ME_core = expr:(ME_pre ME_post) {return _node("ME_core", expr);}
ME_pre = expr:(pre_core ME spaces?) {return _node("ME_pre", expr);}
ME_post = expr:(post_core) {return _node("ME_post", expr);}

//         terminator for ME
MEhU_core = expr:(MEhU_pre MEhU_post) {return _node("MEhU_core", expr);}
MEhU_pre = expr:(pre_core MEhU spaces?) {return _node("MEhU_pre", expr);}
MEhU_post = expr:(post_core) {return _node("MEhU_post", expr);}

//         change sumti to operand, inverse of LI
MOhE_core = expr:(MOhE_pre MOhE_post) {return _node("MOhE_core", expr);}
MOhE_pre = expr:(pre_core MOhE spaces?) {return _node("MOhE_pre", expr);}
MOhE_post = expr:(post_core) {return _node("MOhE_post", expr);}

//         motion tense marker
MOhI_core = expr:(MOhI_pre MOhI_post) {return _node("MOhI_core", expr);}
MOhI_pre = expr:(pre_core MOhI spaces?) {return _node("MOhI_pre", expr);}
MOhI_post = expr:(post_core) {return _node("MOhI_post", expr);}

//         change number to selbri
MOI_core = expr:(MOI_pre MOI_post) {return _node("MOI_core", expr);}
MOI_pre = expr:(pre_core MOI spaces?) {return _node("MOI_pre", expr);}
MOI_post = expr:(post_core) {return _node("MOI_post", expr);}

//         bridi negation
NA_core = expr:(NA_pre NA_post) {return _node("NA_core", expr);}
NA_pre = expr:(pre_core NA spaces?) {return _node("NA_pre", expr);}
NA_post = expr:(post_core) {return _node("NA_post", expr);}

//         attached to words to negate them
NAI_core = expr:(NAI_pre NAI_post) {return _node("NAI_core", expr);}
NAI_pre = expr:(pre_core NAI spaces?) {return _node("NAI_pre", expr);}
NAI_post = expr:(post_core) {return _node("NAI_post", expr);}

//         scalar negation
NAhE_core = expr:(NAhE_pre NAhE_post) {return _node("NAhE_core", expr);}
NAhE_pre = expr:(pre_core NAhE spaces?) {return _node("NAhE_pre", expr);}
NAhE_post = expr:(post_core) {return _node("NAhE_post", expr);}

//         change a selbri into an operator
NAhU_core = expr:(NAhU_pre NAhU_post) {return _node("NAhU_core", expr);}
NAhU_pre = expr:(pre_core NAhU spaces?) {return _node("NAhU_pre", expr);}
NAhU_post = expr:(post_core) {return _node("NAhU_post", expr);}

//         change selbri to operand; inverse of MOI
NIhE_core = expr:(NIhE_pre NIhE_post) {return _node("NIhE_core", expr);}
NIhE_pre = expr:(pre_core NIhE spaces?) {return _node("NIhE_pre", expr);}
NIhE_post = expr:(post_core) {return _node("NIhE_post", expr);}

//         new paragraph; change of subject
NIhO_core = expr:(sentence_sa* NIhO_pre NIhO_post) {return _node("NIhO_core", expr);}
NIhO_pre = expr:(pre_core NIhO spaces?) {return _node("NIhO_pre", expr);}
NIhO_post = expr:(su_core* post_core) {return _node("NIhO_post", expr);}

//         attaches a subordinate clause to a sumti
NOI_core = expr:(NOI_pre NOI_post) {return _node("NOI_core", expr);}
NOI_pre = expr:(pre_core NOI spaces?) {return _node("NOI_pre", expr);}
NOI_post = expr:(post_core) {return _node("NOI_post", expr);}

FW_core = expr:(FW_pre FW_post) {return _node("FW_core", expr);}
FW_pre = expr:(pre_core FW spaces?) {return _node("FW_pre", expr);}
FW_post = expr:(post_core) {return _node("FW_post", expr);}

//         abstraction
NU_core = expr:(NU_pre NU_post) {return _node("NU_core", expr);}
NU_pre = expr:(pre_core NU spaces?) {return _node("NU_pre", expr);}
NU_post = expr:(post_core) {return _node("NU_post", expr);}

//         change operator to selbri; inverse of MOhE
NUhA_core = expr:(NUhA_pre NUhA_post) {return _node("NUhA_core", expr);}
NUhA_pre = expr:(pre_core NUhA spaces?) {return _node("NUhA_pre", expr);}
NUhA_post = expr:(post_core) {return _node("NUhA_post", expr);}

//         marks the start of a termset
NUhI_core = expr:(NUhI_pre NUhI_post) {return _node("NUhI_core", expr);}
NUhI_pre = expr:(pre_core NUhI spaces?) {return _node("NUhI_pre", expr);}
NUhI_post = expr:(post_core) {return _node("NUhI_post", expr);}

//         marks the middle and end of a termset
NUhU_core = expr:(NUhU_pre NUhU_post) {return _node("NUhU_core", expr);}
NUhU_pre = expr:(pre_core NUhU spaces?) {return _node("NUhU_pre", expr);}
NUhU_post = expr:(post_core) {return _node("NUhU_post", expr);}
// NUhU_no_SA_handling = pre_core NUhU post_core


//         numbers and numeric punctuation
PA_core = expr:(PA_pre PA_post) {return _node("PA_core", expr);}
PA_pre = expr:(pre_core PA spaces?) {return _node("PA_pre", expr);}
PA_post = expr:(post_core) {return _node("PA_post", expr);}
// PA_no_SA_handling = pre_core PA post_core

//         afterthought termset connective prefix
PEhE_core = expr:(PEhE_pre PEhE_post) {return _node("PEhE_core", expr);}
PEhE_pre = expr:(pre_core PEhE spaces?) {return _node("PEhE_pre", expr);}
PEhE_post = expr:(post_core) {return _node("PEhE_post", expr);}
// PEhE_no_SA_handling = pre_core PEhE post_core

//         forethought (Polish) flag
PEhO_core = expr:(PEhO_pre PEhO_post) {return _node("PEhO_core", expr);}
PEhO_pre = expr:(pre_core PEhO spaces?) {return _node("PEhO_pre", expr);}
PEhO_post = expr:(post_core) {return _node("PEhO_post", expr);}
// PEhO_no_SA_handling = pre_core PEhO post_core

//         directions in time
PU_core = expr:(PU_pre PU_post) {return _node("PU_core", expr);}
PU_pre = expr:(pre_core PU spaces?) {return _node("PU_pre", expr);}
PU_post = expr:(post_core) {return _node("PU_post", expr);}
// PU_no_SA_handling = pre_core PU post_core


//         flag for modified interpretation of GOhI
RAhO_core = expr:(RAhO_pre RAhO_post) {return _node("RAhO_core", expr);}
RAhO_pre = expr:(pre_core RAhO spaces?) {return _node("RAhO_pre", expr);}
RAhO_post = expr:(post_core) {return _node("RAhO_post", expr);}
// RAhO_no_SA_handling = pre_core RAhO post_core

//         converts number to extensional tense
ROI_core = expr:(ROI_pre ROI_post) {return _node("ROI_core", expr);}
ROI_pre = expr:(pre_core ROI spaces?) {return _node("ROI_pre", expr);}
ROI_post = expr:(post_core) {return _node("ROI_post", expr);}
// ROI_no_SA_handling = pre_core ROI post_core

SA_core = expr:(SA_pre SA_post) {return _node("SA_core", expr);}
SA_pre = expr:(pre_core SA spaces?) {return _node("SA_pre", expr);}
SA_post = expr:(spaces?) {return _node("SA_post", expr);}

//         metalinguistic eraser to the beginning of

//                                    the current utterance

//         conversions
SE_core = expr:(SE_pre SE_post) {return _node("SE_core", expr);}
SE_pre = expr:(pre_core SE spaces?) {return _node("SE_pre", expr);}
SE_post = expr:(post_core) {return _node("SE_post", expr);}
// SE_no_SA_handling = pre_core SE post_core

//         metalinguistic bridi insert marker
SEI_core = expr:(SEI_pre SEI_post) {return _node("SEI_core", expr);}
SEI_pre = expr:(pre_core SEI spaces?) {return _node("SEI_pre", expr);}
SEI_post = expr:(post_core) {return _node("SEI_post", expr);}
// SEI_no_SA_handling = pre_core SEI post_core

//         metalinguistic bridi end marker
SEhU_core = expr:(SEhU_pre SEhU_post) {return _node("SEhU_core", expr);}
SEhU_pre = expr:(pre_core SEhU spaces?) {return _node("SEhU_pre", expr);}
SEhU_post = expr:(post_core) {return _node("SEhU_post", expr);}
// SEhU_no_SA_handling = pre_core SEhU post_core

//         metalinguistic single word eraser
SI_core = expr:(spaces? SI spaces?) {return _node("SI_core", expr);}

//         metalinguistic eraser of the entire text
SU_core = expr:(SU_pre SU_post) {return _node("SU_core", expr);}
SU_pre = expr:(pre_core SU spaces?) {return _node("SU_pre", expr);}
SU_post = expr:(post_core) {return _node("SU_post", expr);}


//         tense interval properties
TAhE_core = expr:(TAhE_pre TAhE_post) {return _node("TAhE_core", expr);}
TAhE_pre = expr:(pre_core TAhE spaces?) {return _node("TAhE_pre", expr);}
TAhE_post = expr:(post_core) {return _node("TAhE_post", expr);}
// TAhE_no_SA_handling = pre_core TAhE post_core

//         closing gap for MEX constructs
TEhU_core = expr:(TEhU_pre TEhU_post) {return _node("TEhU_core", expr);}
TEhU_pre = expr:(pre_core TEhU spaces?) {return _node("TEhU_pre", expr);}
TEhU_post = expr:(post_core) {return _node("TEhU_post", expr);}
// TEhU_no_SA_handling = pre_core TEhU post_core

//         start compound lerfu
TEI_core = expr:(TEI_pre TEI_post) {return _node("TEI_core", expr);}
TEI_pre = expr:(pre_core TEI spaces?) {return _node("TEI_pre", expr);}
TEI_post = expr:(post_core) {return _node("TEI_post", expr);}
// TEI_no_SA_handling = pre_core TEI post_core

//         left discursive parenthesis
TO_core = expr:(TO_pre TO_post) {return _node("TO_core", expr);}
TO_pre = expr:(pre_core TO spaces?) {return _node("TO_pre", expr);}
TO_post = expr:(post_core) {return _node("TO_post", expr);}
// TO_no_SA_handling = pre_core TO post_core

//         right discursive parenthesis
TOI_core = expr:(TOI_pre TOI_post) {return _node("TOI_core", expr);}
TOI_pre = expr:(pre_core TOI spaces?) {return _node("TOI_pre", expr);}
TOI_post = expr:(post_core) {return _node("TOI_post", expr);}
// TOI_no_SA_handling = pre_core TOI post_core

//         multiple utterance scope mark
TUhE_core = expr:(TUhE_pre TUhE_post) {return _node("TUhE_core", expr);}
TUhE_pre = expr:(pre_core TUhE spaces?) {return _node("TUhE_pre", expr);}
TUhE_post = expr:(su_core* post_core) {return _node("TUhE_post", expr);}
// TUhE_no_SA_handling = pre_core TUhE su_core* post_core

//         multiple utterance end scope mark
TUhU_core = expr:(TUhU_pre TUhU_post) {return _node("TUhU_core", expr);}
TUhU_pre = expr:(pre_core TUhU spaces?) {return _node("TUhU_pre", expr);}
TUhU_post = expr:(post_core) {return _node("TUhU_post", expr);}
// TUhU_no_SA_handling = pre_core TUhU post_core


//         attitudinals, observationals, discursives
UI_core = expr:(UI_pre UI_post) {return _node("UI_core", expr);}
UI_pre = expr:(pre_core UI spaces?) {return _node("UI_pre", expr);}
UI_post = expr:(post_core) {return _node("UI_post", expr);}
// UI_no_SA_handling = pre_core UI post_core


//         distance in space_time
VA_core = expr:(VA_pre VA_post) {return _node("VA_core", expr);}
VA_pre = expr:(pre_core VA spaces?) {return _node("VA_pre", expr);}
VA_post = expr:(post_core) {return _node("VA_post", expr);}
// VA_no_SA_handling = pre_core VA post_core

//         end simple bridi or bridi_tail
VAU_core = expr:(VAU_pre VAU_post) {return _node("VAU_core", expr);}
VAU_pre = expr:(pre_core VAU spaces?) {return _node("VAU_pre", expr);}
VAU_post = expr:(post_core) {return _node("VAU_post", expr);}
// VAU_no_SA_handling = pre_core VAU post_core

//         left MEX bracket
VEI_core = expr:(VEI_pre VEI_post) {return _node("VEI_core", expr);}
VEI_pre = expr:(pre_core VEI spaces?) {return _node("VEI_pre", expr);}
VEI_post = expr:(post_core) {return _node("VEI_post", expr);}
// VEI_no_SA_handling = pre_core VEI post_core

//         right MEX bracket
VEhO_core = expr:(VEhO_pre VEhO_post) {return _node("VEhO_core", expr);}
VEhO_pre = expr:(pre_core VEhO spaces?) {return _node("VEhO_pre", expr);}
VEhO_post = expr:(post_core) {return _node("VEhO_post", expr);}
// VEhO_no_SA_handling = pre_core VEhO post_core

//         MEX operator
VUhU_core = expr:(VUhU_pre VUhU_post) {return _node("VUhU_core", expr);}
VUhU_pre = expr:(pre_core VUhU spaces?) {return _node("VUhU_pre", expr);}
VUhU_post = expr:(post_core) {return _node("VUhU_post", expr);}
// VUhU_no_SA_handling = pre_core VUhU post_core

//         space_time interval size
VEhA_core = expr:(VEhA_pre VEhA_post) {return _node("VEhA_core", expr);}
VEhA_pre = expr:(pre_core VEhA spaces?) {return _node("VEhA_pre", expr);}
VEhA_post = expr:(post_core) {return _node("VEhA_post", expr);}
// VEhA_no_SA_handling = pre_core VEhA post_core

//         space_time dimensionality marker
VIhA_core = expr:(VIhA_pre VIhA_post) {return _node("VIhA_core", expr);}
VIhA_pre = expr:(pre_core VIhA spaces?) {return _node("VIhA_pre", expr);}
VIhA_post = expr:(post_core) {return _node("VIhA_post", expr);}
// VIhA_no_SA_handling = pre_core VIhA post_core

VUhO_core = expr:(VUhO_pre VUhO_post) {return _node("VUhO_core", expr);}
VUhO_pre = expr:(pre_core VUhO spaces?) {return _node("VUhO_pre", expr);}
VUhO_post = expr:(post_core) {return _node("VUhO_post", expr);}
// VUhO_no_SA_handling = pre_core VUhO post_core

// glue between logically connected sumti and relative clauses


//         subscripting operator
XI_core = expr:(XI_pre XI_post) {return _node("XI_core", expr);}
XI_pre = expr:(pre_core XI spaces?) {return _node("XI_pre", expr);}
XI_post = expr:(post_core) {return _node("XI_post", expr);}
// XI_no_SA_handling = pre_core XI post_core


//         hesitation
// Very very special case.  Handled in the morphology section.
// Y_core = spaces? Y spaces?


//         event properties _ inchoative, etc.
ZAhO_core = expr:(ZAhO_pre ZAhO_post) {return _node("ZAhO_core", expr);}
ZAhO_pre = expr:(pre_core ZAhO spaces?) {return _node("ZAhO_pre", expr);}
ZAhO_post = expr:(post_core) {return _node("ZAhO_post", expr);}
// ZAhO_no_SA_handling = pre_core ZAhO post_core

//         time interval size tense
ZEhA_core = expr:(ZEhA_pre ZEhA_post) {return _node("ZEhA_core", expr);}
ZEhA_pre = expr:(pre_core ZEhA spaces?) {return _node("ZEhA_pre", expr);}
ZEhA_post = expr:(post_core) {return _node("ZEhA_post", expr);}
// ZEhA_no_SA_handling = pre_core ZEhA post_core

//         lujvo glue
ZEI_core = expr:(ZEI_pre ZEI_post) {return _node("ZEI_core", expr);}
// ZEI_core_no_SA = ZEI_pre_no_SA ZEI ZEI_post
ZEI_pre = expr:(pre_core ZEI spaces?) {return _node("ZEI_pre", expr);}
// ZEI_pre_no_SA = pre_core
ZEI_post = expr:(spaces?) {return _node("ZEI_post", expr);}
// ZEI_no_SA_handling = pre_core ZEI post_core

//         time distance tense
ZI_core = expr:(ZI_pre ZI_post) {return _node("ZI_core", expr);}
ZI_pre = expr:(pre_core ZI spaces?) {return _node("ZI_pre", expr);}
ZI_post = expr:(post_core) {return _node("ZI_post", expr);}
// ZI_no_SA_handling = pre_core ZI post_core

//         conjoins relative clauses
ZIhE_core = expr:(ZIhE_pre ZIhE_post) {return _node("ZIhE_core", expr);}
ZIhE_pre = expr:(pre_core ZIhE spaces?) {return _node("ZIhE_pre", expr);}
ZIhE_post = expr:(post_core) {return _node("ZIhE_post", expr);}
// ZIhE_no_SA_handling = pre_core ZIhE post_core

//         single word metalinguistic quote marker
ZO_core = expr:(ZO_pre ZO_post) {return _node("ZO_core", expr);}
ZO_pre = expr:(pre_core ZO spaces? any_word spaces?) {return _node("ZO_pre", expr);}
ZO_post = expr:(post_core) {return _node("ZO_post", expr);}
// ZO_no_SA_handling = pre_core ZO spaces? any_word spaces?

//         delimited quote marker
ZOI_core = expr:(ZOI_pre ZOI_post) {return _node("ZOI_core", expr);}
ZOI_pre = expr:(pre_core ZOI spaces? zoi_open spaces? (zoi_word spaces)* zoi_close spaces?) {return _node("ZOI_pre", expr);}
ZOI_post = expr:(post_core) {return _node("ZOI_post", expr);}
ZOI_start = expr:(!ZOI_pre ZOI) {return _node("ZOI_start", expr);}
// ZOI_no_SA_handling = pre_core ZOI spaces? zoi_open zoi_word* zoi_close spaces?

//         prenex terminator (not elidable)
ZOhU_core = expr:(ZOhU_pre ZOhU_post) {return _node("ZOhU_core", expr);}
ZOhU_pre = expr:(pre_core ZOhU spaces?) {return _node("ZOhU_pre", expr);}
ZOhU_post = expr:(post_core) {return _node("ZOhU_post", expr);}
// ZOhU_no_SA_handling = pre_core ZOhU post_core

// BEGIN BETA: gaJA, guJA
ga_core = expr:(ga_pre ga_post) {return _node("ga_core", expr);}
ga_pre = expr:(pre_core ga_word spaces?) {return _node("ga_pre", expr);}
ga_post = expr:(post_core) {return _node("ga_post", expr);}
ga_word = expr:(&cmavo ( g a ) &post_word) {return _node("ga_word", expr);}

gu_core = expr:(gu_pre gu_post) {return _node("gu_core", expr);}
gu_pre = expr:(pre_core gu_word spaces?) {return _node("gu_pre", expr);}
gu_post = expr:(post_core) {return _node("gu_post", expr);}
gu_word = expr:(&cmavo ( g u ) &post_word) {return _node("gu_word", expr);}
// END BETA: gaJA, guJA

// BEGIN BETA: Experimental selmaho

GOhOI_core = expr:(GOhOI_pre GOhOI_post) {return _node("GOhOI_core", expr);}
GOhOI_pre = expr:(pre_core GOhOI spaces? any_word spaces?) {return _node("GOhOI_pre", expr);}
GOhOI_post = expr:(post_core) {return _node("GOhOI_post", expr);}

IAU_core = expr:(IAU_pre IAU_post) {return _node("IAU_core", expr);}
IAU_pre = expr:(pre_core IAU spaces?) {return _node("IAU_pre", expr);}
IAU_post = expr:(post_core) {return _node("IAU_post", expr);}

// BETA: Attempt to formalize lo'ai..sa'ai..le'ai replacement expressions.
//       Possibly ungrammatical replacement expressions.
LOhAI_core = expr:(LOhAI_pre LOhAI_post) {return _node("LOhAI_core", expr);}
LOhAI_pre = expr:(pre_core (LOhAI spaces? (!LOhAI !LEhAI any_word)*)? (LOhAI spaces? (!LOhAI !LEhAI any_word)*)? LEhAI spaces?) {return _node("LOhAI_pre", expr);}
LOhAI_post = expr:(post_core) {return _node("LOhAI_post", expr);}

LOhOI_core = expr:(LOhOI_pre LOhOI_post) {return _node("LOhOI_core", expr);}
LOhOI_pre = expr:(pre_core LOhOI spaces?) {return _node("LOhOI_pre", expr);}
LOhOI_post = expr:(post_core) {return _node("LOhOI_post", expr);}

MEhOI_core = expr:(MEhOI_pre MEhOI_post) {return _node("MEhOI_core", expr);}
MEhOI_pre = expr:(pre_core MEhOI spaces? zohoi_word spaces?) {return _node("MEhOI_pre", expr);}
MEhOI_post = expr:(post_core) {return _node("MEhOI_post", expr);}

NOIhA_core = expr:(NOIhA_pre NOIhA_post) {return _node("NOIhA_core", expr);}
NOIhA_pre = expr:(pre_core NOIhA spaces?) {return _node("NOIhA_pre", expr);}
NOIhA_post = expr:(post_core) {return _node("NOIhA_post", expr);}

KUhAU_core = expr:(KUhAU_pre KUhAU_post) {return _node("KUhAU_core", expr);}
KUhAU_pre = expr:(pre_core KUhAU spaces?) {return _node("KUhAU_pre", expr);}
KUhAU_post = expr:(post_core) {return _node("KUhAU_post", expr);}

ZOhOI_core = expr:(ZOhOI_pre ZOhOI_post) {return _node("ZOhOI_core", expr);}
ZOhOI_pre = expr:(pre_core ZOhOI spaces? zohoi_word spaces?) {return _node("ZOhOI_pre", expr);}
ZOhOI_post = expr:(post_core) {return _node("ZOhOI_post", expr);}

// END BETA: Experimental selmaho


// ___ MORPHOLOGY ___

CMEVLA = expr:(cmevla) {return _node("CMEVLA", expr);}
BRIVLA = expr:(gismu / lujvo / fuhivla) {return _node("BRIVLA", expr);}

// BETA: GOhOI / KUhAU / LEhAI / LOhAI / LOhOI / NOIhA / ZOhOI / MEhOI / IAU
CMAVO = expr:(BAI / BAhE / BE / BEI / BEhO / BIhE / BIhI / BO / BOI / BU / BW / BY / CAhA / CAI / CEI / CEhE / CO / COI / CU / CUhE / DAhO / DOI / DOhU / FA / FAhA / FAhO / FEhE / FEhU / FIhO / FOI / FUhA / FUhE / FUhO / GA / GAhO / GEhU / GI / GIhA / GOI / GOhA / GOhOI / GUhA / I / IAU / JA / JAI / JOhI / JOI / KE / KEhE / KEI / KI / KOhA / KU / KUhAU / KUhE / KUhO / LA / LAI / LAU / LAhE / LE / LEhAI / LEhU / LI / LIhU / LOhAI / LOhO / LOhOI / LOhU / LU / LUhU / MAhO / MAI / ME / MEhOI / MEhU / MOhE / MOhI / MOI / NA / NAI / NAhE / NAhU / NIhE / NIhO / NOI / NOIhA / NU / NUhA / NUhI / NUhU / PA / PEhE / PEhO / PU / RAhO / ROI / SA / SE / SEI / SEhU / SI / SU / TAhE / TEhU / TEI / TO / TOI / TUhE / TUhU / UI / VA / VAU / VEI / VEhO / VUhU / VEhA / VIhA / VUhO / XI / XOI / ZAhO / ZEhA / ZEI / ZI / ZIhE / ZO / ZOI / ZOhOI / ZOhU / cmavo) {return _node("CMAVO", expr);}

// This is a Parsing Expression Grammar for the morphology of Lojban.
// See http://www.pdos.lcs.mit.edu/~baford/packrat/
//
// All rules have the form
//
// name = peg_expression
//
// which means that the grammatical construct "name" is parsed using
// "peg_expression".
//
// 1) Concatenation is expressed by juxtaposition with no operator symbol.
// 2) / represents *ORDERED* alternation (choice). If the first
// option succeeds, the others will never be checked.
// 3) ? indicates that the element to the left is optional.
// 4) * represents optional repetition of the construct to the left.
// 5) + represents one_or_more repetition of the construct to the left.
// 6) () serves to indicate the grouping of the other operators.
// 7) & indicates that the element to the right must follow (but the
// marked element itself does not absorb anything).
// 8) ! indicates that the element to the right must not follow (the
// marked element itself does not absorb anything).
// 9) . represents any character.
// 10) ' ' or " " represents a literal string.
// 11) [] represents a character class.
//
// Repetitions grab as much as they can.
//
//
// ___ GRAMMAR ___
// This grammar classifies words by their morphological class (cmevla,
// gismu, lujvo, fuhivla, cmavo, and non_lojban_word).
//
//The final section sorts cmavo into grammatical classes (A, BAI, BAhE, ..., ZOhU).
//
// mi'e ((xorxes))

//___________________________________________________________________

// words = expr:(pause? (word pause?)*) { return _join(expr); }

// word = expr:lojban_word / non_lojban_word { return expr; }

// lojban_word = expr:(cmevla / cmavo / brivla) { return expr; }
lojban_word = expr:(CMEVLA / CMAVO / BRIVLA) {return _node("lojban_word", expr);}

any_word = expr:(lojban_word spaces?) {return _node("any_word", expr);}

// === ZOI quote handling ===

// Pure PEG cannot handle ZOI quotes, because it cannot check whether the closing
// delimiter is the same as the opening one.
// ZOI quote handling is the only part of Lojban's grammar that needs mechanisms
// external to the pure PEG grammar to be implemented properly; those mechanisms
// are implementation-specific.

zoi_open = expr:(lojban_word) { _push(expr, ""); return _node("zoi_open", expr); }
// Non-PEG: Remember the value matched by this zoi_open.

zoi_word_2 = expr:(non_space+) {return ["zoi_word_2", _join(expr)];}

zoi_word = expr:(zoi_word_2) !{ return _peek_eq(expr, ""); } { return _node("zoi_word", expr); }
// Non-PEG: Match successfully only if different from the most recent zoi_open.

zoi_close = expr:(any_word) &{ return _peek_eq(expr, ""); } { if (_g_last_pred_val) _pop(""); return _node("zoi_close", expr); }
// Non-PEG: Match successfully only if identical to the most recent zoi_open.

// BETA: ZOhOI, MEhOI
zohoi_word = expr:(non_space+) {return _node("zohoi_word", expr);}

//___________________________________________________________________

vowel_final_opaque_name = expr:(VFON_unstressed_syllable* onset !y &stressed nucleus !cmevla &post_word) {return _node("vowel_final_opaque_name", expr);}

VFON_unstressed_syllable = expr:(!stressed syllable / consonantal_syllable) {return _node("VFON_unstressed_syllable", expr);}

cmevla = expr:(jbocmevla / zifcmevla) {return _node("cmevla", expr);}

zifcmevla = expr:(!h (nucleus / glide / h / consonant !pause / digit)* consonant &pause) {return _node("zifcmevla", expr);}

jbocmevla = expr:(&zifcmevla (any_syllable / digit)+ &pause) {return _node("jbocmevla", expr);}

//cmevla = !h cmevla_syllable* &consonant coda? consonantal_syllable* onset &pause

//cmevla_syllable = !doi_la_lai_lahi coda? consonantal_syllable* onset nucleus / digit

//doi_la_lai_lahi = (d o i / l a (h? i)?) !h !nucleus

//___________________________________________________________________

cmavo = expr:(!cmevla !CVCy_lujvo cmavo_form &post_word) {return _node("cmavo", expr);}

CVCy_lujvo = expr:(CVC_rafsi y h? initial_rafsi* brivla_core / stressed_CVC_rafsi y short_final_rafsi) {return _node("CVCy_lujvo", expr);}

cmavo_form = expr:(!h !cluster onset (nucleus h)* (!stressed nucleus / nucleus !cluster) / y+ / digit) {return _node("cmavo_form", expr);}

//___________________________________________________________________

brivla = expr:(!cmavo initial_rafsi* brivla_core) {return _node("brivla", expr);}

brivla_core = expr:(fuhivla / gismu / CVV_final_rafsi / stressed_initial_rafsi short_final_rafsi) {return _node("brivla_core", expr);}

stressed_initial_rafsi = expr:(stressed_extended_rafsi / stressed_y_rafsi / stressed_y_less_rafsi) {return _node("stressed_initial_rafsi", expr);}

initial_rafsi = expr:(extended_rafsi / y_rafsi / !any_extended_rafsi y_less_rafsi !any_extended_rafsi) {return _node("initial_rafsi", expr);}

//___________________________________________________________________

any_extended_rafsi = expr:(fuhivla / extended_rafsi / stressed_extended_rafsi) {return _node("any_extended_rafsi", expr);}

fuhivla = expr:(fuhivla_head stressed_syllable consonantal_syllable* final_syllable) {return _node("fuhivla", expr);}

stressed_extended_rafsi = expr:(stressed_brivla_rafsi / stressed_fuhivla_rafsi) {return _node("stressed_extended_rafsi", expr);}

extended_rafsi = expr:(brivla_rafsi / fuhivla_rafsi) {return _node("extended_rafsi", expr);}

stressed_brivla_rafsi = expr:(&unstressed_syllable brivla_head stressed_syllable h y) {return _node("stressed_brivla_rafsi", expr);}

brivla_rafsi = expr:(&(syllable consonantal_syllable* syllable) brivla_head h y h?) {return _node("brivla_rafsi", expr);}

stressed_fuhivla_rafsi = expr:(fuhivla_head stressed_syllable consonantal_syllable* !h onset y) {return _node("stressed_fuhivla_rafsi", expr);}

fuhivla_rafsi = expr:(&unstressed_syllable fuhivla_head !h onset y h?) {return _node("fuhivla_rafsi", expr);}

fuhivla_head = expr:(!rafsi_string brivla_head) {return _node("fuhivla_head", expr);}

brivla_head = expr:(!cmavo !slinkuhi !h &onset unstressed_syllable*) {return _node("brivla_head", expr);}

slinkuhi = expr:(!rafsi_string consonant rafsi_string) {return _node("slinkuhi", expr);}

rafsi_string = expr:(y_less_rafsi* (gismu / CVV_final_rafsi / stressed_y_less_rafsi short_final_rafsi / y_rafsi / stressed_y_rafsi / stressed_y_less_rafsi? initial_pair y / hy_rafsi / stressed_hy_rafsi)) {return _node("rafsi_string", expr);}

//___________________________________________________________________

gismu = expr:((initial_pair stressed_vowel / consonant stressed_vowel consonant) &final_syllable consonant vowel &post_word) {return _node("gismu", expr);}

CVV_final_rafsi = expr:(consonant stressed_vowel h &final_syllable vowel &post_word) {return _node("CVV_final_rafsi", expr);}

short_final_rafsi = expr:(&final_syllable (consonant diphthong / initial_pair vowel) &post_word) {return _node("short_final_rafsi", expr);}

stressed_y_rafsi = expr:((stressed_long_rafsi / stressed_CVC_rafsi) y) {return _node("stressed_y_rafsi", expr);}

stressed_y_less_rafsi = expr:(stressed_CVC_rafsi !y / stressed_CCV_rafsi / stressed_CVV_rafsi) {return _node("stressed_y_less_rafsi", expr);}

stressed_long_rafsi = expr:(initial_pair stressed_vowel consonant / consonant stressed_vowel consonant consonant) {return _node("stressed_long_rafsi", expr);}

stressed_CVC_rafsi = expr:(consonant stressed_vowel consonant) {return _node("stressed_CVC_rafsi", expr);}

stressed_CCV_rafsi = expr:(initial_pair stressed_vowel) {return _node("stressed_CCV_rafsi", expr);}

stressed_CVV_rafsi = expr:(consonant (unstressed_vowel h stressed_vowel / stressed_diphthong) r_hyphen?) {return _node("stressed_CVV_rafsi", expr);}

y_rafsi = expr:((long_rafsi / CVC_rafsi) y h?) {return _node("y_rafsi", expr);}

y_less_rafsi = expr:(!y_rafsi !stressed_y_rafsi !hy_rafsi !stressed_hy_rafsi (CVC_rafsi / CCV_rafsi / CVV_rafsi) !h) {return _node("y_less_rafsi", expr);}

hy_rafsi = expr:((long_rafsi vowel / CCV_rafsi / CVV_rafsi) h y h?) {return _node("hy_rafsi", expr);}

stressed_hy_rafsi = expr:((long_rafsi stressed_vowel / stressed_CCV_rafsi / stressed_CVV_rafsi) h y) {return _node("stressed_hy_rafsi", expr);}

long_rafsi = expr:(initial_pair unstressed_vowel consonant / consonant unstressed_vowel consonant consonant) {return _node("long_rafsi", expr);}

CVC_rafsi = expr:(consonant unstressed_vowel consonant) {return _node("CVC_rafsi", expr);}

CCV_rafsi = expr:(initial_pair unstressed_vowel) {return _node("CCV_rafsi", expr);}

CVV_rafsi = expr:(consonant (unstressed_vowel h unstressed_vowel / unstressed_diphthong) r_hyphen?) {return _node("CVV_rafsi", expr);}

r_hyphen = expr:(r &consonant / n &r) {return _node("r_hyphen", expr);}

//___________________________________________________________________

final_syllable = expr:(onset !y !stressed nucleus !cmevla &post_word) {return _node("final_syllable", expr);}

stressed_syllable = expr:(&stressed syllable / syllable &stress) {return _node("stressed_syllable", expr);}

stressed_diphthong = expr:(&stressed diphthong / diphthong &stress) {return _node("stressed_diphthong", expr);}

stressed_vowel = expr:(&stressed vowel / vowel &stress) {return _node("stressed_vowel", expr);}

unstressed_syllable = expr:(!stressed syllable !stress / consonantal_syllable) {return _node("unstressed_syllable", expr);}

unstressed_diphthong = expr:(!stressed diphthong !stress) {return _node("unstressed_diphthong", expr);}

unstressed_vowel = expr:(!stressed vowel !stress) {return _node("unstressed_vowel", expr);}

//// FIX: Xorxes' fix for fu'ivla rafsi stress
stress = expr:((consonant / glide)* h? y? syllable pause) {return _node("stress", expr);}

stressed = expr:(onset comma* [AEIOUWáéíóúẃàèìòùẁ]) {return _node("stressed", expr);}

any_syllable = expr:(onset nucleus coda? / consonantal_syllable) {return _node("any_syllable", expr);}

syllable = expr:(onset !y nucleus coda?) {return _node("syllable", expr);}

//// FIX: preventing {bla'ypre} from being a valid lujvo
consonantal_syllable = expr:(consonant &syllabic coda) {return _node("consonantal_syllable", expr);}

coda = expr:(!any_syllable consonant &any_syllable / syllabic? consonant? &pause) {return _node("coda", expr);}

onset = expr:(h / glide / initial) {return _node("onset", expr);}

nucleus = expr:(vowel / diphthong / y !nucleus) {return _node("nucleus", expr);}

//_________________________________________________________________

glide = expr:((i / u) &nucleus) {return _node("glide", expr);}

diphthong = expr:((a i !i / a u !u / e i !i / o i !i / o u !u / e u !u) !nucleus) {return _node("diphthong", expr);}

vowel = expr:((a / e / i / o / u / w) !nucleus) {return _node("vowel", expr);}

a = expr:(comma* [aAáà]) {return _node("a", expr);}

e = expr:(comma* [eEéè]) {return _node("e", expr);}

i = expr:(comma* [iIíì]) {return _node("i", expr);}

o = expr:(comma* [oOóò]) {return _node("o", expr);}

u = expr:(comma* [uUúù]) {return _node("u", expr);}

w = expr:(comma* [wWẃẁ]) {return _node("w", expr);}

y = expr:(comma* [yY] !(!y nucleus)) {return _node("y", expr);}



//___________________________________________________________________

cluster = expr:(consonant consonant+) {return _node("cluster", expr);}

initial_pair = expr:(&initial consonant consonant !consonant) {return _node("initial_pair", expr);}

initial = expr:((affricate / sibilant? other? liquid?) !consonant !glide) {return _node("initial", expr);}

affricate = expr:(t c / t s / d j / d z) {return _node("affricate", expr);}

liquid = expr:(l / r) {return _node("liquid", expr);}

other = expr:(p / t !l / k / f / x / b / d !l / g / v / m / n !liquid) {return _node("other", expr);}

sibilant = expr:(c / s !x / (j / z) !n !liquid) {return _node("sibilant", expr);}

consonant = expr:(voiced / unvoiced / syllabic) {return _node("consonant", expr);}

syllabic = expr:(l / m / n / r) {return _node("syllabic", expr);}

voiced = expr:(b / d / g / j / v / z) {return _node("voiced", expr);}

unvoiced = expr:(c / f / k / p / s / t / x) {return _node("unvoiced", expr);}

l = expr:(comma* [lL] !h !glide !l) {return _node("l", expr);}

m = expr:(comma* [mM] !h !glide !m !z) {return _node("m", expr);}

n = expr:(comma* [nN] !h !glide !n !affricate) {return _node("n", expr);}

r = expr:(comma* [rR] !h !glide !r) {return _node("r", expr);}

b = expr:(comma* [bB] !h !glide !b !unvoiced) {return _node("b", expr);}

d = expr:(comma* [dD] !h !glide !d !unvoiced) {return _node("d", expr);}

g = expr:(comma* [gG] !h !glide !g !unvoiced) {return _node("g", expr);}

v = expr:(comma* [vV] !h !glide !v !unvoiced) {return _node("v", expr);}

j = expr:(comma* [jJ] !h !glide !j !z !unvoiced) {return _node("j", expr);}

z = expr:(comma* [zZ] !h !glide !z !j !unvoiced) {return _node("z", expr);}

s = expr:(comma* [sS] !h !glide !s !c !voiced) {return _node("s", expr);}

c = expr:(comma* [cC] !h !glide !c !s !x !voiced) {return _node("c", expr);}

x = expr:(comma* [xX] !h !glide !x !c !k !voiced) {return _node("x", expr);}

k = expr:(comma* [kK] !h !glide !k !x !voiced) {return _node("k", expr);}

f = expr:(comma* [fF] !h !glide !f !voiced) {return _node("f", expr);}

p = expr:(comma* [pP] !h !glide !p !voiced) {return _node("p", expr);}

t = expr:(comma* [tT] !h !glide !t !voiced) {return _node("t", expr);}

h = expr:(comma* ['h] &nucleus) {return _node("h", expr);}

//___________________________________________________________________

digit = expr:(comma* [0123456789] !h !nucleus) {return _node("digit", expr);}

post_word = expr:(pause / !nucleus lojban_word) {return _node("post_word", expr);}

pause = expr:(comma* space_char+ / EOF) {return _node("pause", expr);}

EOF = expr:(comma* !.) {return _node("EOF", expr);}

comma = expr:([,]) {return _node("comma", expr);}

// This is an orphan rule.
non_lojban_word = expr:(!lojban_word non_space+) {return _node("non_lojban_word", expr);}

non_space = expr:(!space_char .) {return _join(expr);}

//Unicode_style and escaped chars not compatible with cl_peg
space_char = expr:([.\t\n\r?!\u0020]) {return _join(expr);}

// space_char = [.?! ] / space_char1 / space_char2
// space_char1 = '    '
// space_char2 = ''

//___________________________________________________________________

spaces = expr:(!Y initial_spaces) {return _node("spaces", expr);}

initial_spaces = expr:((comma* space_char / !ybu Y)+ EOF? / EOF) {return ["initial_spaces", _join(expr)];}

ybu = expr:(Y space_char* BU) {return _node("ybu", expr);}

lujvo = expr:(!gismu !fuhivla brivla) {return _node("lujvo", expr);}

//___________________________________________________________________

BAI = expr:(&cmavo ( d u h o / s i h u / z a u / k i h i / d u h i / c u h u / t u h i / t i h u / d i h o / j i h u / r i h a / n i h i / m u h i / k i h u / v a h u / k o i / c a h i / t a h i / p u h e / j a h i / k a i / b a i / f i h e / d e h i / c i h o / m a u / m u h u / r i h i / r a h i / k a h a / p a h u / p a h a / l e h a / k u h u / t a i / b a u / m a h i / c i h e / f a u / p o h i / c a u / m a h e / c i h u / r a h a / p u h a / l i h e / l a h u / b a h i / k a h i / s a u / f a h e / b e h i / t i h i / j a h e / g a h a / v a h o / j i h o / m e h a / d o h e / j i h e / p i h o / g a u / z u h e / m e h e / r a i ) &post_word) {return _node("BAI", expr);}

BAhE = expr:(&cmavo ( b a h e / z a h e ) &post_word) {return _node("BAhE", expr);}

BE = expr:(&cmavo ( b e ) &post_word) {return _node("BE", expr);}

BEI = expr:(&cmavo ( b e i ) &post_word) {return _node("BEI", expr);}

BEhO = expr:(&cmavo ( b e h o / b e u ) &post_word) {return _node("BEhO", expr);}

BIhE = expr:(&cmavo ( b i h e ) &post_word) {return _node("BIhE", expr);}

BIhI = expr:(&cmavo ( m i h i / b i h o / b i h i ) &post_word) {return _node("BIhI", expr);}

BO = expr:(&cmavo ( b o ) &post_word) {return _node("BO", expr);}

BOI = expr:(&cmavo ( b o i ) &post_word) {return _node("BOI", expr);}

BU = expr:(&cmavo ( b u ) &post_word) {return _node("BU", expr);}

BW = expr:(&cmavo ( b w ) &post_word) {return _node("BW", expr);}

// BETA: a'y, e'y, i'y, o'y, u'y, iy, uy
BY = expr:(&cmavo ( ybu / j o h o / r u h o / g e h o / j e h o / l o h a / n a h a / s e h e / t o h a / g a h e / y h y / a h y / e h y / i h y / o h y / u h y / i y / w h y / u y / b y / c y / d y / f y / g y / j y / k y / l y / m y / n y / p y / r y / s y / t y / v y / x y / z y ) &post_word) {return _node("BY", expr);}

// BETA: bi'ai
CAhA = expr:(&cmavo ( b i h a i / c a h a / p u h i / n u h o / k a h e ) &post_word) {return _node("CAhA", expr);}

CAI = expr:(&cmavo ( p e i / c a i / c u h i / s a i / r u h e ) &post_word) {return _node("CAI", expr);}

CEI = expr:(&cmavo ( c e i ) &post_word) {return _node("CEI", expr);}

CEhE = expr:(&cmavo ( c e h e ) &post_word) {return _node("CEhE", expr);}

CO = expr:(&cmavo ( c o ) &post_word) {return _node("CO", expr);}

// BETA: di'ai, jo'au, co'oi, da'oi, ki'ai, sa'ei
COI = expr:(&cmavo ( s o i / d i h a i / j o h a u / c o h o i / d a h o i / k i h a i / s a h e i / j u h i / c o i / f i h i / t a h a / m u h o / f e h o / c o h o / p e h u / k e h o / n u h e / r e h i / b e h e / j e h e / m i h e / k i h e / v i h o ) &post_word) {return _node("COI", expr);}

CU = expr:(&cmavo ( c u ) &post_word) {return _node("CU", expr);}

CUhE = expr:(&cmavo ( c u h e / n a u ) &post_word) {return _node("CUhE", expr);}

DAhO = expr:(&cmavo ( d a h o ) &post_word) {return _node("DAhO", expr);}

DOI = expr:(&cmavo ( d o i ) &post_word) {return _node("DOI", expr);}

DOhU = expr:(&cmavo ( d o u / d o h u ) &post_word) {return _node("DOhU", expr);}

FA = expr:(&cmavo ( f a i / f a / f e / f o / f u / f i h a / f i ) &post_word) {return _node("FA", expr);}

FAhA = expr:(&cmavo ( d u h a / b e h a / n e h u / v u h a / g a h u / t i h a / n i h a / c a h u / z u h a / r i h u / r u h u / r e h o / t e h e / b u h u / n e h a / p a h o / n e h i / t o h o / z o h i / z e h o / z o h a / f a h a ) &post_word &post_word) {return _node("FAhA", expr);}

FAhO = expr:(&cmavo ( f a h o ) &post_word) {return _node("FAhO", expr);}

FEhE = expr:(&cmavo ( f e h e ) &post_word) {return _node("FEhE", expr);}

FEhU = expr:(&cmavo ( f e h u ) &post_word) {return _node("FEhU", expr);}

FIhO = expr:(&cmavo ( f i h o ) &post_word) {return _node("FIhO", expr);}

FOI = expr:(&cmavo ( f o i ) &post_word) {return _node("FOI", expr);}

FUhA = expr:(&cmavo ( f u h a ) &post_word) {return _node("FUhA", expr);}

FUhE = expr:(&cmavo ( f u h e ) &post_word) {return _node("FUhE", expr);}

FUhO = expr:(&cmavo ( f u h o ) &post_word) {return _node("FUhO", expr);}

GA = expr:(&cmavo ( g e h i / g e u / g e / g o / g a / g u ) &post_word) {return _node("GA", expr);}

GAhO = expr:(&cmavo ( k e h i / g a h o ) &post_word) {return _node("GAhO", expr);}

GEhU = expr:(&cmavo ( g e h u ) &post_word) {return _node("GEhU", expr);}

GI = expr:(&cmavo ( g i ) &post_word) {return _node("GI", expr);}

GIhA = expr:(&cmavo ( g i h e / g i h i / g i h o / g i h a / g i h u ) &post_word) {return _node("GIhA", expr);}

GOI = expr:(&cmavo ( n o h u / n e / g o i / p o h u / p e / p o h e / p o ) &post_word) {return _node("GOI", expr);}

GOhA = expr:(&cmavo ( m o / n e i / g o h u / g o h o / g o h i / n o h a / g o h e / g o h a / d u / b u h a / b u h e / b u h i / c o h e ) &post_word) {return _node("GOhA", expr);}

GUhA = expr:(&cmavo ( g u h e / g u h i / g u h o / g u h a / g u h u ) &post_word) {return _node("GUhA", expr);}

GW = expr:(&cmavo ( g w ) &post_word) {return _node("GW", expr);}

I = expr:(&cmavo ( i / a / e / o / u / w ) &post_word) {return _node("I", expr);}

JA = expr:(&cmavo ( j e h i / j e u / j e / j o / j a / j u ) &post_word) {return _node("JA", expr);}

JAI = expr:(&cmavo ( j a i ) &post_word) {return _node("JAI", expr);}

JOhI = expr:(&cmavo ( j o h i ) &post_word) {return _node("JOhI", expr);}

JOI = expr:(&cmavo ( f a h u / p i h u / j o i / c e h o / c e / j o h u / k u h a / j o h e / j u h e ) &post_word) {return _node("JOI", expr);}

KE = expr:(&cmavo ( k e ) &post_word) {return _node("KE", expr);}

KEhE = expr:(&cmavo ( k e h e ) &post_word) {return _node("KEhE", expr);}

KEI = expr:(&cmavo ( k e i ) &post_word) {return _node("KEI", expr);}

KI = expr:(&cmavo ( k i ) &post_word) {return _node("KI", expr);}

// BETA: xai, zu'ai
KOhA = expr:(&cmavo ( z u h a i / d a h u / d a h e / d i h u / d i h e / d e h u / d e h e / d e i / d o h i / m i h o / m a h a / m i h a / d o h o / k o h a / f o h u / k o h e / k o h i / k o h o / k o h u / f o h a / f o h e / f o h i / f o h o / v o h a / v o h e / v o h i / v o h o / v o h u / r u / r i / r a / t a / t u / t i / z i h o / k e h a / m a / z u h i / z o h e / c e h u / x a i / d a / d e / d i / k o / m i / d o ) &post_word) {return _node("KOhA", expr);}

KU = expr:(&cmavo ( k u ) &post_word) {return _node("KU", expr);}

KUhE = expr:(&cmavo ( k u h e ) &post_word) {return _node("KUhE", expr);}

KUhO = expr:(&cmavo ( k u h o ) &post_word) {return _node("KUhO", expr);}

// BETA: la'ei
LA = expr:(&cmavo ( l a h e i / l a h i / l a ) &post_word) {return _node("LA", expr);}

LAI = expr:(&cmavo ( l a i ) &post_word) {return _node("LAI", expr);}

LAU = expr:(&cmavo ( c e h a / l a u / z a i / t a u ) &post_word) {return _node("LAU", expr);}

// BETA: zo'ei
LAhE = expr:(&cmavo ( z o h e i / t u h a / l u h a / l u h o / l a h e / v u h i / l u h i / l u h e ) &post_word) {return _node("LAhE", expr);}

// BETA: me'ei, mo'oi, ri'oi
LE = expr:(&cmavo ( l w / t w / r w / m e h e i / m o h o i / r i h o i / l e i / l o i / l e h i / l o h i / l e h e / l o h e / l o / l e ) &post_word) {return _node("LE", expr);}

LEhU = expr:(&cmavo ( l e h u ) &post_word) {return _node("LEhU", expr);}

LI = expr:(&cmavo ( m e h o / l i ) &post_word) {return _node("LI", expr);}

LIhU = expr:(&cmavo ( l i h u ) &post_word) {return _node("LIhU", expr);}

LOhO = expr:(&cmavo ( l o h o ) &post_word) {return _node("LOhO", expr);}

LOhU = expr:(&cmavo ( l o h u ) &post_word) {return _node("LOhU", expr);}

// BETA: la'au
LU = expr:(&cmavo ( l a h a u / l u ) &post_word) {return _node("LU", expr);}

LUhU = expr:(&cmavo ( l u h u ) &post_word) {return _node("LUhU", expr);}

MAhO = expr:(&cmavo ( m a h o ) &post_word) {return _node("MAhO", expr);}

// BETA: ju'ai
MAI = expr:(&cmavo ( m o h o / m a i / j u h a i ) &post_word) {return _node("MAI", expr);}

// BETA: me'au
ME = expr:(&cmavo (m e h a u / m e) &post_word) {return _node("ME", expr);}

MEhU = expr:(&cmavo ( m e h u ) &post_word) {return _node("MEhU", expr);}

MOhE = expr:(&cmavo ( m o h e ) &post_word) {return _node("MOhE", expr);}

MOhI = expr:(&cmavo ( m o h i ) &post_word) {return _node("MOhI", expr);}

MOI = expr:(&cmavo ( m e i / m o i / s i h e / c u h o / v a h e ) &post_word) {return _node("MOI", expr);}

NA = expr:(&cmavo ( j a h a / n a ) &post_word) {return _node("NA", expr);}

// BETA: ja'ai
NAI = expr:(&cmavo ( n a i / j a h a i ) &post_word) {return _node("NAI", expr);}

NAhE = expr:(&cmavo ( t o h e / j e h a / n a h e / n o h e ) &post_word) {return _node("NAhE", expr);}

// BETA: ji'oi
NAhU = expr:(&cmavo ( n a h u / j i h o i / j w ) &post_word) {return _node("NAhU", expr);}

NIhE = expr:(&cmavo ( n i h e ) &post_word) {return _node("NIhE", expr);}

NIhO = expr:(&cmavo ( n i h o / n o h i ) &post_word) {return _node("NIhO", expr);}

NOI = expr:(&cmavo ( v o i / n o i / p o i ) &post_word) {return _node("NOI", expr);}

// BETA: poi'i, kai'u

FW = expr:(&cmavo ( f w ) &post_word) {return _node("FW", expr);}

NU = expr:(&cmavo ( f u h u / f w h a / p o i h i / k a i h u / n i / d u h u / s i h o / n u / l i h i / k a / j e i / s u h u / z u h o / m u h e / p u h u / z a h i ) &post_word) {return _node("NU", expr);}

NUhA = expr:(&cmavo ( n u h a ) &post_word) {return _node("NUhA", expr);}

NUhI = expr:(&cmavo ( n u h i ) &post_word) {return _node("NUhI", expr);}

NUhU = expr:(&cmavo ( n u h u ) &post_word) {return _node("NUhU", expr);}

// BETA: xo'e, su'oi, ro'oi
PA = expr:(&cmavo ( s u h o i / r o h o i / x o h e / d a u / f e i / g a i / j a u / r e i / v a i / p i h e / p i / f i h u / z a h u / m e h i / n i h u / k i h o / c e h i / m a h u / r a h e / d a h a / s o h a / j i h i / s u h o / s u h e / r o / r a u / s o h u / s o h i / s o h e / s o h o / m o h a / d u h e / t e h o / k a h o / c i h i / t u h o / x o / p a i / n o h o / n o / p a / r e / c i / v o / m u / x a / z e / b i / s o / digit ) &post_word) {return _node("PA", expr);}

PEhE = expr:(&cmavo ( p e h e ) &post_word) {return _node("PEhE", expr);}

PEhO = expr:(&cmavo ( p e h o ) &post_word) {return _node("PEhO", expr);}

PU = expr:(&cmavo ( b a / p u / c a ) &post_word) {return _node("PU", expr);}

RAhO = expr:(&cmavo ( r a h o ) &post_word) {return _node("RAhO", expr);}

// BETA: va'ei, mu'ei
ROI = expr:(&cmavo ( r e h u / r o i / v a h e i / m u h e i ) &post_word) {return _node("ROI", expr);}

SA = expr:(&cmavo ( s a ) &post_word) {return _node("SA", expr);}

SE = expr:(&cmavo ( s e / t e / v e / x e ) &post_word) {return _node("SE", expr);}

SEI = expr:(&cmavo ( s e i / t i h o ) &post_word) {return _node("SEI", expr);}

SEhU = expr:(&cmavo ( s e h u ) &post_word) {return _node("SEhU", expr);}

// BETA: ze'ei
SI = expr:(&cmavo ( z e h e i / s i ) &post_word) {return _node("SI", expr);}

SU = expr:(&cmavo ( s u ) &post_word) {return _node("SU", expr);}

TAhE = expr:(&cmavo ( r u h i / t a h e / d i h i / n a h o ) &post_word) {return _node("TAhE", expr);}

TEhU = expr:(&cmavo ( t e h u ) &post_word) {return _node("TEhU", expr);}

TEI = expr:(&cmavo ( t e i ) &post_word) {return _node("TEI", expr);}

TO = expr:(&cmavo ( t o h i / t o ) &post_word) {return _node("TO", expr);}

TOI = expr:(&cmavo ( t o i ) &post_word) {return _node("TOI", expr);}

TUhE = expr:(&cmavo ( t u h e ) &post_word) {return _node("TUhE", expr);}

TUhU = expr:(&cmavo ( t u h u ) &post_word) {return _node("TUhU", expr);}

// BETA: ko'oi, si'au, o'ai, xe'e, xo'o
UI = expr:(&cmavo ( x w / k o h o i / s i h a u / a h o i / o h a i / x e h e / x o h o / i h a / i e / a h e / u h i / i h o / i h e / a h a / i a / o h i / o h e / e h e / o i / u o / e h i / u h o / a u / u a / a h i / i h u / i i / u h a / u i / a h o / a i / a h u / i u / e i / o h o / e h a / u u / o h a / o h u / u h u / e h o / i o / e h u / u e / i h i / u h e / b a h a / j a h o / c a h e / s u h a / t i h e / k a h u / s e h o / z a h a / p e h i / r u h a / j u h a / t a h o / r a h u / l i h a / b a h u / m u h a / d o h a / t o h u / v a h i / p a h e / z u h u / s a h e / l a h a / k e h u / s a h u / d a h i / j e h u / s a h a / k a u / t a h u / n a h i / j o h a / b i h u / l i h o / p a u / m i h u / k u h i / j i h a / s i h a / p o h o / p e h a / r o h i / r o h e / r o h o / r o h u / r o h a / r e h e / l e h o / j u h o / f u h i / d a i / g a h i / z o h o / b e h u / r i h e / s e h i / s e h a / v u h e / k i h a / x u / g e h e / b u h o ) &post_word) {return _node("UI", expr);}

VA = expr:(&cmavo ( v i / v a / v u ) &post_word) {return _node("VA", expr);}

VAU = expr:(&cmavo ( v a u ) &post_word) {return _node("VAU", expr);}

VEI = expr:(&cmavo ( v e i ) &post_word) {return _node("VEI", expr);}

VEhO = expr:(&cmavo ( v e h o ) &post_word) {return _node("VEhO", expr);}

VUhU = expr:(&cmavo ( g e h a / f u h u / p i h i / f e h i / v u h u / s u h i / j u h u / g e i / p a h i / f a h i / t e h a / c u h a / v a h a / n e h o / d e h o / f e h a / s a h o / r e h a / r i h o / s a h i / p i h a / s i h i ) &post_word) {return _node("VUhU", expr);}

VEhA = expr:(&cmavo ( v e h u / v e h a / v e h i / v e h e ) &post_word) {return _node("VEhA", expr);}

VIhA = expr:(&cmavo ( v i h i / v i h a / v i h u / v i h e ) &post_word) {return _node("VIhA", expr);}

VUhO = expr:(&cmavo ( v u h o ) &post_word) {return _node("VUhO", expr);}

XI = expr:(&cmavo ( x i ) &post_word) {return _node("XI", expr);}

XOI = expr:(&cmavo ( x o i ) &post_word) {return _node("XOI", expr);}

Y = expr:(&cmavo ( y+ ) &post_word) {return _node("Y", expr);}

// BETA: xa'o
ZAhO = expr:(&cmavo ( c o h i / p u h o / c o h u / m o h u / c a h o / c o h a / d e h a / b a h o / d i h a / z a h o / x a h o ) &post_word) {return _node("ZAhO", expr);}

ZEhA = expr:(&cmavo ( z e h u / z e h a / z e h i / z e h e ) &post_word) {return _node("ZEhA", expr);}

ZEI = expr:(&cmavo ( z e i ) &post_word) {return _node("ZEI", expr);}

ZI = expr:(&cmavo ( z u / z a / z i ) &post_word) {return _node("ZI", expr);}

ZIhE = expr:(&cmavo ( z i h e ) &post_word) {return _node("ZIhE", expr);}

// BETA: ma'oi
ZO = expr:(&cmavo ( z o / m a h o i ) &post_word) {return _node("ZO", expr);}

ZOI = expr:(&cmavo ( z o i / l a h o ) &post_word) {return _node("ZOI", expr);}

// BETA: ce'ai
ZOhU = expr:(&cmavo ( c e h a i / z o h u / z o u ) &post_word) {return _node("ZOhU", expr);}

// BEGIN BETA: Experimental selmaho

GOhOI = expr:(&cmavo ( g o h o i ) &post_word) {return _node("GOhOI", expr);}
IAU = expr:(&cmavo ( i a u ) &post_word) {return _node("IAU", expr);}
KUhAU = expr:(&cmavo ( k u h a u ) &post_word) {return _node("KUhAU", expr);}
LEhAI = expr:(&cmavo ( l e h a i ) &post_word) {return _node("LEhAI", expr);}
LOhAI = expr:(&cmavo ( l o h a i / s a h a i ) &post_word) {return _node("LOhAI", expr);}
LOhOI = expr:(&cmavo ( l o h o i / x u h u ) &post_word) {return _node("LOhOI", expr);}
NOIhA = expr:(&cmavo ( n o i h o h a / p o i h o h a / n o i h a / p o i h a / s o i h a ) &post_word) {return _node("NOIhA", expr);}
ZOhOI = expr:(&cmavo ( z o h o i / l a h o i / r a h o i ) &post_word) {return _node("ZOhOI", expr);}
MEhOI = expr:(&cmavo ( m e h o i ) &post_word) {return _node("MEhOI", expr);}

// END BETA: Experimental selmaho

