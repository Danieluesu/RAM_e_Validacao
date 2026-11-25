library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity BANCO_ULA is
    port( 
        clk_BU        : in  std_logic;
        rst_BU        : in  std_logic;
        wr_en_BU      : in  std_logic;
        cte           : in  signed(31 downto 0); -- constante a ser usada na ULA
        seletor_cte   : in  std_logic; -- seletor que define se a ULA vai receber uma constante
        seletor_1_BU  : in  std_logic;
        seletor_2_BU  : in  std_logic;
        Z_BU          : out std_logic;
        OV_BU         : out std_logic;
        N_BU          : out std_logic;
        r1_BU         : in  unsigned(2 downto 0);
        r2_BU         : in  unsigned(2 downto 0);
        wr_BU         : in  unsigned(2 downto 0);
        data_BU       : in  signed(31 downto 0);
        resultado_BU  : out signed(31 downto 0);
        data_r2_RAM   : out signed(31 downto 0); -- saida de dados do banco de registradores para a RAM   
        seletor_RAM   : in  std_logic; -- seletor que define se a ULA vai enviar o resultado para a RAM
        resultado_RAM : out unsigned(6 downto 0); -- saida de dados da ULA para a RAM
        numero_primo  : out signed(31 downto 0) 
    );
end entity;

architecture a_BANCO_ULA of BANCO_ULA is

    component banco is
        port(
             clk_banco   : in  std_logic;
             rst_banco   : in  std_logic;
             wr_en_banco : in  std_logic;
             r1          : in  unsigned(2 downto 0);
             r2          : in  unsigned(2 downto 0);
             wr          : in  unsigned(2 downto 0);
             data_wr     : in  signed(31 downto 0);
             data_r1     : out signed(31 downto 0);
             data_r2     : out signed(31 downto 0)
        );
    end component;
    
    component ula is
        port(
             prim_valor    : in  signed(31 downto 0);
             seg_valor     : in  signed(31 downto 0);
             seletor_1     : in  std_logic;
             seletor_2     : in  std_logic;
             resultado     : out signed(31 downto 0);
             OV            : out std_logic;
             Z             : out std_logic;
             N             : out std_logic;
             resultado_RAM : out unsigned(6 downto 0);
             seletor_RAM   : in std_logic
        );
    end component;
    
    signal conexao_r1_prim_val, conexao_r2_mux_cte : signed(31 downto 0);
    signal saida_mux_cte                           : signed(31 downto 0);
    signal aux_data_r2_RAM                         : signed(31 downto 0);

begin
    inst_banco: banco port map(
                      clk_banco   => clk_BU, 
                      rst_banco   => rst_BU, 
                      wr_en_banco => wr_en_BU,
                      wr          => wr_BU, 
                      r1          => r1_Bu, 
                      r2          => r2_BU,
                      data_r1     => conexao_r1_prim_val,
                      data_r2     => conexao_r2_mux_cte,
                      data_wr     => data_BU
    );

    aux_data_r2_RAM <= conexao_r2_mux_cte;
    data_r2_RAM     <= aux_data_r2_RAM;

    saida_mux_cte <= cte when seletor_cte = '1' else
                     conexao_r2_mux_cte;
    
    inst_ula: ula port map(
                          prim_valor    => conexao_r1_prim_val, 
                          seg_valor     => saida_mux_cte,
                          seletor_1     => seletor_1_BU, 
                          seletor_2     => seletor_2_BU,
                          resultado     => resultado_BU,
                          Z             => Z_BU,
                          OV            => OV_BU,
                          N             => N_BU,
                          resultado_RAM => resultado_RAM,
                          seletor_RAM   => seletor_RAM
                  );

    numero_primo <= conexao_r2_mux_cte when r2_BU = "100" else to_signed(0, 32);
                       
end architecture;