let
    esc = builtins.fromJSON ''"\u001b"'';
    white = "█";
    black = " ";

    rem = a: b:
        a - (a / b) * b;
    get_field = from: n: m:
        builtins.map (x: builtins.genList (i: if (builtins.substring i 1 x) == "." then 0 else 1) m) (builtins.filter (x: (builtins.isString x) && ((builtins.stringLength x) == m)) (builtins.split "\n" (builtins.readFile from)));
    spaces = x: 
        builtins.toString (builtins.genList (a: "") (x + 1));
    max = x: y:
        if x > y then
            x
        else
            y;

    get_screen = field: iteration: max_iterations: n: m:
        let 
            text1 = "${builtins.toString n}x${builtins.toString m}";
            text2 = "${builtins.toString iteration}/${builtins.toString max_iterations}";
            width = 4 + 2 * m + max (builtins.stringLength text1) (builtins.stringLength "${builtins.toString max_iterations}/${builtins.toString max_iterations}");
            title = "Game of Life (in Nix)";
            title_width = builtins.stringLength title;
            t1 = spaces (width - 4 - 2 * m - (builtins.stringLength text1)) + text1;
            t2 = spaces (width - 4 - 2 * m - (builtins.stringLength text2)) + text2;
            t3 = builtins.foldl' (x: y: x + y) "" (builtins.genList (x: "#") (2 * m));
            
            screen_start = (spaces ((width - title_width) / 2)) + title + "\n" + " #" + t3 + "#\n ";
        in
            screen_start + (builtins.toString (builtins.genList (i: "#" + (if i == n then t3 else (builtins.foldl' (a: e: if e == 0 then a + black + black else a + white + white) "" (builtins.elemAt field i))) + "# " + (if i == n - 1 then t1 else if i == n then t2 else "") + "\n") (n + 1)));
    
    update_field = field: n: m:
        let 
            tmp = builtins.genList (i: builtins.genList (j: { value = builtins.elemAt (builtins.elemAt field i) j; i = i; j = j; }) m) n;
            count_neighbors = i: j:
                (builtins.foldl' builtins.add 0 (builtins.concatLists (builtins.map (a: builtins.map (b: builtins.elemAt (builtins.elemAt field (rem (i + a + n) n)) (rem (j + b + m) m) ) [ (-1) 0 1 ]) [ (-1) 0 1 ]))) - (builtins.elemAt (builtins.elemAt field i) j);
            map_func = v: i: j:
                let 
                    c = count_neighbors i j;
                in
                    if v == 0 then
                        if c == 3 then
                            1
                        else
                            0
                    else 
                        if (c >= 2) && (c <= 3) then
                            1
                        else
                            0;
            updated_field = builtins.map (arr: builtins.map (x: map_func (x.value) (x.i) (x.j)) arr) tmp;
        in
            updated_field;

    main = iterations: cnt: field_path: n: m:
        let 
            field = get_field field_path n m;
            fields = builtins.genList (i: if i == 0 then field else update_field (builtins.elemAt fields (i - 1)) n m) (iterations + 1);
            screens = builtins.genList (i: get_screen (builtins.elemAt fields i) i iterations n m) (iterations + 1);
            result = builtins.toString (builtins.concatLists (builtins.map (x: builtins.genList (i: esc + "[H" + x) cnt) screens));
        in
            esc + "[2J" + esc + "[?25l" + result + esc + "[?25h";
in
    main     100 # Number of generations to simulate
            3000 # How many times to copy frame (it depends on speed)
         ./field # Path to input field file
              10 # Grid height (must be > 0)
              10 # Grid width (must be > 3)
