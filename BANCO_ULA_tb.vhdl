library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity BANCO_ULA_tb is
end entity;

architecture a_BANCO_ULA_tb of BANCO_ULA_tb is

    component BANCO_ULA is
        port( 
            cte          : in  unsigned(31 downto 0);
            seletor_cte  : in  std_logic; 
            seletor_1_BU : in  std_logic;
            seletor_2_BU : in  std_logic;
            Z_BU         : out std_logic;
            V_BU         : out std_logic;
            N_BU         : out std_logic;
            clk_BU       : in  std_logic;
            rst_BU       : in  std_logic;
            wr_en_BU     : in  std_logic;
            r1_BU        : in  unsigned(2 downto 0);
            r2_BU        : in  unsigned(2 downto 0);
            wr_BU        : in  unsigned(2 downto 0)
        );
    end component;

    constant period_time   : time := 100 ns;
    signal   finished      : std_logic := '0';
    signal   cte           : unsigned(31 downto 0);
    signal   mux_cte       : std_logic; 
    signal   seletor_1_ULA : std_logic;
    signal   seletor_2_ULA : std_logic;
    signal   Z_ULA         : std_logic;
    signal   V_ULA         : std_logic;
    signal   N_ULA         : std_logic;
    signal   clock         : std_logic;
    signal   reset         : std_logic;
    signal   write_en      : std_logic;
    signal   reg_r1        : unsigned(2 downto 0);
    signal   reg_r2        : unsigned(2 downto 0);
    signal   reg_wr        : unsigned(2 downto 0);

begin
    uut: BANCO_ULA port map(
        cte          => cte,
        seletor_cte  => mux_cte,
        seletor_1_BU => seletor_1_ULA,
        seletor_2_BU => seletor_2_ULA,
        Z_BU         => Z_ULA,
        V_BU         => V_ULA,
        N_BU         => N_ULA,
        clk_BU       => clock,
        rst_BU       => reset,
        wr_en_BU     => write_en,
        r1_BU        => reg_r1,
        r2_BU        => reg_r2,
        wr_BU        => reg_wr
    );

reset_global: process
    begin
        reset <= '1';
        wait for period_time*2; -- espera 2 clocks, pra garantir
        reset <= '0';
        wait;
    end process reset_global;
    
sim_time_proc: process
    begin
        wait for 1500 ns;         -- <== TEMPO TOTAL DA SIMULAÇÃO!!!
        finished <= '1';
        wait;
    end process sim_time_proc;

clk_proc: process
    begin                       -- gera clock até que sim_time_proc termine
        while finished /= '1' loop
            clock <= '0';
            wait for period_time/2;
            clock <= '1';
            wait for period_time/2;
        end loop;
        wait;
    end process clk_proc;

process                     
   begin
      wait for 200 ns;

     -- LD: 0x0000000 -> R0
      write_en <= '1';
      cte <= x"00000000";
      mux_cte <= '1';
      seletor_1_ULA <= '1'; 
      seletor_2_ULA <= '0';
      reg_wr <= "000";

      wait for 100 ns;

      -- LD: 0x0000002 -> R1
      write_en <= '1';
      cte <= x"00000002";
      mux_cte <= '1';
      seletor_1_ULA <= '1';
      seletor_2_ULA <= '0';
      reg_wr <= "001";

      wait for 100 ns;

      -- LD: 0x0000004 -> R2
      write_en <= '1';
      cte <= x"00000004";
      mux_cte <= '1';
      seletor_1_ULA <= '1';
      seletor_2_ULA <= '0';
      reg_wr <= "010";       

      wait for 100 ns;

      -- LD: 0x0000006 -> R3
      write_en <= '1';
      cte <= x"00000006";
      mux_cte <= '1';
      seletor_1_ULA <= '1';
      seletor_2_ULA <= '0';
      reg_wr <= "011"; 

      wait for 100 ns;

      --LD: 0x0000008 -> R4
      write_en <= '1';
      cte <= x"00000008";
      mux_cte <= '1';
      seletor_1_ULA <= '1';
      seletor_2_ULA <= '0';
      reg_wr <= "100"; 

      wait for 100 ns;

      -- ADD  R0 + R1 -> R4
      write_en <= '1';
      mux_cte <= '0';
      reg_r1 <= "000";
      reg_r2 <= "001";
      seletor_1_ULA <= '0';
      seletor_2_ULA <= '0';
      reg_wr <= "100";
      
      wait for 100 ns;

      -- ADD  R0 + cte -> R2
      write_en <= '1';
      mux_cte <= '1';
      reg_r1 <= "000";
      cte <= x"00000002";
      seletor_1_ULA <= '0';
      seletor_2_ULA <= '0';
      reg_wr <= "010";

      wait for 100 ns;

      -- SUB  R0 - cte -> R4
      write_en <= '1';
      mux_cte <= '1';
      reg_r1 <= "000";
      cte <= x"00000222";
      seletor_1_ULA <= '0';
      seletor_2_ULA <= '1';
      reg_wr <= "100";
      -- R4 = 0 - 0x00000222 = 0xFFFFFDEE
      wait for 100 ns;

      -- SUB R2 - R1 ->  R2
      write_en <= '1';
      mux_cte <= '0';
      reg_r1 <= "010";
      reg_r2 <= "001";
      seletor_1_ULA <= '0';
      seletor_2_ULA <= '1';
      reg_wr <= "010";

      wait for 100 ns;

      --LD: 0x0008888 -> R4
      write_en <= '1';
      cte <= x"00008888";
      mux_cte <= '1';
      seletor_1_ULA <= '1';
      seletor_2_ULA <= '0';
      reg_wr <= "100";

      wait for 100 ns;

      -- ADD  R4 + cte -> R3
      write_en <= '1';
      mux_cte <= '1';
      reg_r1 <= "100";
      cte <= x"00002222";
      seletor_1_ULA <= '0';
      seletor_2_ULA <= '0';
      reg_wr <= "011";

      wait for 100 ns;

      -- ADD  R2 + R3 -> R1
      write_en <= '1';
      mux_cte <= '0';
      reg_r1 <= "010";
      reg_r2 <= "011";
      seletor_1_ULA <= '0';
      seletor_2_ULA <= '0';
      reg_wr <= "001";

      wait for 100 ns;

      -- SUB  R1 - R3 -> R1
      write_en <= '1';
      mux_cte <= '0';
      reg_r1 <= "001";
      reg_r2 <= "011";
      seletor_1_ULA <= '0';
      seletor_2_ULA <= '1';
      reg_wr <= "001";

      wait for 100 ns;

      -- SUB  R2 - cte -> R1
      write_en <= '1';
      mux_cte <= '1';
      reg_r1 <= "010";
      cte <= x"12345678";
      seletor_1_ULA <= '0';
      seletor_2_ULA <= '1';
      reg_wr <= "010";

      wait;

   end process;
   
end architecture;