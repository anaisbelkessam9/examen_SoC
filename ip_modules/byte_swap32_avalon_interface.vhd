library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity byte_swap32_avalon_interface is
    port (
        clock      : in  std_logic;
        resetn     : in  std_logic;
        
        address    : in  std_logic_vector(1 downto 0);
        chipselect : in  std_logic;
        write      : in  std_logic;
        read       : in  std_logic;
        byteenable : in  std_logic_vector(3 downto 0);
        writedata  : in  std_logic_vector(31 downto 0);
        readdata   : out std_logic_vector(31 downto 0)
    );
end entity byte_swap32_avalon_interface;

architecture behavioral of byte_swap32_avalon_interface is

    -- Registres de stockage internes
    signal input_register : std_logic_vector(31 downto 0) := (others => '0');
    signal mode_selection : std_logic := '0';
    signal result_swapped : std_logic_vector(31 downto 0);
    
    -- Declaration composant swap
    component byte_swap32 is
        port (
            data_in  : in  std_logic_vector(31 downto 0);
            mode     : in  std_logic;
            data_out : out std_logic_vector(31 downto 0)
        );
    end component;

begin

    -- Instanciation module inversion
    swap_unit : byte_swap32
        port map (
            data_in  => input_register,
            mode     => mode_selection,
            data_out => result_swapped
        );

    -- Gestion des ecritures registres
    write_proc : process(clock, resetn)
    begin
        if resetn = '0' then
            input_register <= (others => '0');
            mode_selection <= '0';
            
        elsif rising_edge(clock) then
            if chipselect = '1' and write = '1' then
                
                case address is
                    
                    -- Registre 0x00 : donnee entree
                    when "00" =>
                        for i in 0 to 3 loop
                            if byteenable(i) = '1' then
                                input_register(8*i+7 downto 8*i) <= writedata(8*i+7 downto 8*i);
                            end if;
                        end loop;
                    
                    -- Registre 0x04 : selection mode
                    when "01" =>
                        if byteenable(0) = '1' then
                            mode_selection <= writedata(0);
                        end if;
                    
                    when others =>
                        null;
                        
                end case;
                
            end if;
        end if;
    end process write_proc;

    -- Gestion des lectures registres
    read_proc : process(chipselect, read, address, input_register, mode_selection, result_swapped)
    begin
        readdata <= (others => '0');
        
        if chipselect = '1' and read = '1' then
            
            case address is
                
                -- Registre 0x00 : lecture valeur stockee
                when "00" =>
                    readdata <= input_register;
                
                -- Registre 0x04 : lecture mode actuel
                when "01" =>
                    readdata(0) <= mode_selection;
                
                -- Registre 0x08 : lecture resultat inversion
                when "10" =>
                    readdata <= result_swapped;
                
                when others =>
                    readdata <= (others => '0');
                    
            end case;
            
        end if;
    end process read_proc;

end architecture behavioral;