library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity banco is
    port( 
        clk_banco   : in  std_logic;
        rst_banco   : in  std_logic;
        wr_en_banco : in  std_logic;
        r1          : in  unsigned(2 downto 0); -- registrador 1
        r2          : in  unsigned(2 downto 0); -- registrador 2
        wr          : in  unsigned(2 downto 0); -- registrador de escrita
        data_wr     : in  signed(31 downto 0); -- dado a ser escrito no registrador de escrita
        data_r1     : out signed(31 downto 0); -- dado lido do registrador 1
        data_r2     : out signed(31 downto 0) -- dado lido do registrador 2
    );
end entity;

architecture a_banco of banco is

    component registrador is
        port( 
            clk_reg   : in  std_logic;
            rst_reg   : in  std_logic;
            wr_en_reg : in  std_logic;
            data_in   : in  signed(31 downto 0);
            data_out  : out signed(31 downto 0)
        );
    end component;
    
    signal out_r0, out_r1, out_r2, out_r3, out_r4, out_r5, out_r6, out_r7 : signed(31 downto 0);
    signal en_r0, en_r1, en_r2, en_r3, en_r4, en_r5, en_r6, en_r7         : std_logic;
    
begin  
    en_r0 <= '1' when wr_en_banco = '1' and wr = "000" else '0';
    en_r1 <= '1' when wr_en_banco = '1' and wr = "001" else '0';
    en_r2 <= '1' when wr_en_banco = '1' and wr = "010" else '0';
    en_r3 <= '1' when wr_en_banco = '1' and wr = "011" else '0';
    en_r4 <= '1' when wr_en_banco = '1' and wr = "100" else '0';
    en_r5 <= '1' when wr_en_banco = '1' and wr = "101" else '0';
    en_r6 <= '1' when wr_en_banco = '1' and wr = "110" else '0';
    en_r7 <= '1' when wr_en_banco = '1' and wr = "111" else '0';
    
    reg0: registrador port map(clk_reg => clk_banco, rst_reg => rst_banco, wr_en_reg => en_r0,         
                       data_in => data_wr, data_out => out_r0); 
    reg1: registrador port map(clk_reg => clk_banco, rst_reg => rst_banco, wr_en_reg => en_r1,         
                       data_in => data_wr, data_out => out_r1);
    reg2: registrador port map(clk_reg => clk_banco, rst_reg => rst_banco, wr_en_reg => en_r2,         
                       data_in => data_wr, data_out => out_r2);
    reg3: registrador port map(clk_reg => clk_banco, rst_reg => rst_banco, wr_en_reg => en_r3,         
                       data_in => data_wr, data_out => out_r3);
    reg4: registrador port map(clk_reg => clk_banco, rst_reg => rst_banco, wr_en_reg => en_r4,         
                       data_in => data_wr, data_out => out_r4);
    reg5: registrador port map(clk_reg => clk_banco, rst_reg => rst_banco, wr_en_reg => en_r5,         
                       data_in => data_wr, data_out => out_r5);
    reg6: registrador port map(clk_reg => clk_banco, rst_reg => rst_banco, wr_en_reg => en_r6,         
                       data_in => data_wr, data_out => out_r6);
    reg7: registrador port map(clk_reg => clk_banco, rst_reg => rst_banco, wr_en_reg => en_r7,         
                       data_in => data_wr, data_out => out_r7);
    
    data_r1 <= out_r0 when r1 = "000" else 
               out_r1 when r1 = "001" else
               out_r2 when r1 = "010" else
               out_r3 when r1 = "011" else
               out_r4 when r1 = "100" else
               out_r5 when r1 = "101" else
               out_r6 when r1 = "110" else
               out_r7 when r1 = "111" else
               (others => '0');
    
    data_r2 <= out_r0 when r2 = "000" else 
               out_r1 when r2 = "001" else
               out_r2 when r2 = "010" else
               out_r3 when r2 = "011" else
               out_r4 when r2 = "100" else
               out_r5 when r2 = "101" else 
               out_r6 when r2 = "110" else 
               out_r7 when r2 = "111" else 
               (others => '0');
    
end architecture;