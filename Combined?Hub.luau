local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer or Players:GetPropertyChangedSignal("LocalPlayer"):Wait() and Players.LocalPlayer

local Fluent, SaveManager, InterfaceManager = loadstring(game:HttpGet("https://raw.githubusercontent.com/discoart/FluentPlus/refs/heads/main/Beta.lua"))()

local Window = Fluent:CreateWindow({
    Title = "Combined Hub",
    SubTitle = "Unknown People",
    Search = true,
    Icon = "rbxassetid://117784816158744",
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 460),
    Acrylic = true,
    Theme = "Aqua",
    MinimizeKey = Enum.KeyCode.LeftControl,
    UserInfo = true,
    UserInfoTop = true,
    UserInfoTitle = game:GetService("Players").LocalPlayer.DisplayName,
    UserInfoSubtitle = "That guy/gir using my hub",
    UserInfoSubtitleColor = Color3.fromRGB(255,255,255)
})

local Minimizer = Fluent:CreateMinimizer({
  Icon = "rbxassetid://100125835889437",
  Size = UDim2.fromOffset(44, 44),
  Position = UDim2.new(0, 320, 0, 24),
  Acrylic = true,
  Corner = 30,
  Transparency = 1,
  Draggable = true,
  IconCorner = 50,
  IconTransparency = 0.1,
  IconDraggable = false,
  Size = UDim2.fromOffset(65,65)
})

Minimizer.Visible = true

local Tabs = {
    BloxFruitHubs = Window:AddTab({ Title = "Blox Fruit Hubs", Icon = "rbxassetid://6368124335" }),
    TSBHubs = Window:AddTab({ Title = "The Strongest Battleground Hubs", Icon = "rbxassetid://6368131852" })
    JJSHubs = Window:AddTab({ Title = "Jujutsu Shenanigans Hubs", Icon = "rbxassetid://11318961758" })
    AVHubs = Window:AddTab({ Title = "Anime Vanguard Hubs", Icon = "rbxassetid:7637027017" })
   ALSHubs = Window:AddTab({ Title = "Anime Last Stand Hubs", Icon = "rbxassetid:6755240650" })
    Settings = Window:AddTab({ Title = "Settings", Icon = "rbxassetid://https://6368110022" })
}

Tabs.BloxFruitHubs:AddParagraph({
        Icon = "rbxassetid://6368128214",
        Title = "Bloc Fruit Hubs Notifier",
        Content = "There are Hubs that are currently working perfectly or NOT"
    })
Tabs.TSBHubs:AddParagraph({
        Icon = "rbxassetid://8052220673",
        Title = "The Strongest Battleground Hubs Notifier",
        Content = "There are Hubs that are currently working perfectly or NOT"
    })
Tabs.JJSHubs:AddParagraph({
        Icon = "rbxassetid://8166292646",
        Title = "Jujutsu Shenanigans Hubs Notifier",
        Content = "There are Hubs that are currently working perfectly or NOT"
    })
Tabs.AVHubs:AddParagraph({
        Icon = "rbxassetid://7637066928",
        Title = "Anime Vanguard Hubs Notifier",
        Content = "There are Hubs that are currently working perfectly or NOT"
    })
Tabs.ALSHubs:AddParagraph({
        Icon = "rbxassetid://7043301688",
        Title = "Anime Last Stand Hubs Notifier",
        Content = "There are Hubs that are currently working perfectly or NOT"
    })
    
    Fluent:Notify({
        Title = "Combined Hub",
        Content = "Welcome to Combined Hub",
        SubContent = "Script has successfully loaded!",
        Duration = 5
    })

local Options = Fluent.Options
local Section = Tabs.BloxFruitHubs:AddSection("This is where you can pick blox fruit hubs", "Bla")
local Section2 = Tabs.TSBHubs:AddSection("This is where you can pick the strongest battleground hubs", "Bla")
local Section2 = Tabs.JJSHubs:AddSection("This is where you can pick Jujutsu Shenanigans hub", "Bla")

Tabs.BloxFruitHubs:AddButton({
        Title = "HOHO Hub V4",
        Description = "HOHO Hub V4 will be executed when you click this button. It hub is blox fruit hack",
        Callback = function()
            Window:Dialog({
                Title = "Maru Hub",
                Content = "Do you really want to execute HOHO Hub V4? ",
                Buttons = {
                    {
                        Title = "Execute",
                        Callback = function()
                            print("Confirmed the dialog.")
                            loadstring(game:HttpGet("https://raw.githubusercontent.com/acsu123/HOHO_H/main/Loading_UI"))()
                        end
                    },
                    {
                        Title = "Cancel",
                        Callback = function()
                            print("Cancelled the dialog.")
                        end
                    }
                }
            })
        end
    })

Tabs.BloxFruitHubs:AddButton({
        Title = "Maru Hub",
        Description = "Maru Hub will be executed when you click this button. But maru hub is blox fruit hub and team Marines ",
        Callback = function()
            Window:Dialog({
                Title = "Maru Hub",
                Content = "Do you really want to execute Maru Hub? ",
                Buttons = {
                    {
                        Title = "Execute",
                        Callback = function()
                            print("Confirmed the dialog.")                            getgenv().Team = "Marines"
                            loadstring(game:HttpGet("https://raw.githubusercontent.com/LuaCrack/KimP/refs/heads/main/MaruHub"))()
                        end
                    },
                    {
                        Title = "Cancel",
                        Callback = function()
                            print("Cancelled the dialog.")
                        end
                    }
                }
            })
        end
    })

Tabs.BloxFruitHubs:AddButton({
        Title = "Shark X Hub",
        Description = "Shark X Hub (No key) will be executed when you click this button. Blox fruit hub",
        Callback = function()
            Window:Dialog({
                Title = "Shark X Hub",
                Content = "Do you really want to execute Shark X Hub? ",
                Buttons = {
                    {
                        Title = "Execute",
                        Callback = function()
                            print("Confirmed the dialog.")                            loadstring(game:HttpGet("https://shorturl.at/kyOxL"))()
                        end
                    },
                    {
                        Title = "Cancel",
                        Callback = function()
                            print("Cancelled the dialog.")
                        end
                    }
                }
            })
        end
    })

Tabs.BloxFruitHubs:AddButton({
        Title = "Hiru Hub",
        Description = "Hiru Hub will be executed when you click this button. Blox fruit hub but only pirates",
        Callback = function()
            Window:Dialog({
                Title = "Hiru Hub",
                Content = "Do you really want to execute Hiru Hub? ",
                Buttons = {
                    {
                        Title = "Execute",
                        Callback = function()
                            print("Confirmed the dialog.")                            getgenv().Team = "Pirates"
                            loadstring(game:HttpGet("https://raw.githubusercontent.com/NGUYENVUDUY1/Source/main/HiruHub.lua"))()
                        end
                    },
                    {
                        Title = "Cancel",
                        Callback = function()
                            print("Cancelled the dialog.")
                        end
                    }
                }
            })
        end
    })

Tabs.BloxFruitHubs:AddButton({
        Title = "Banana Hub",
        Description = "Banana Hub will be executed when you click this button. Blox fruit hub",
        Callback = function()
            Window:Dialog({
                Title = " Hub",
                Content = "Do you really want to execute Banana Hub? ",
                Buttons = {
                    {
                        Title = "Execute",
                        Callback = function()
                            print("Confirmed the dialog.")
                            loadstring(game:HttpGet("https://raw.githubusercontent.com/kimprobloxdz/Banana-Free/refs/heads/main/Protected_5609200582002947.lua.txt"))()
                        end
                    },
                    {
                        Title = "Cancel",
                        Callback = function()
                            print("Cancelled the dialog.")
                        end
                    }
                }
            })
        end
    })

Tabs.TSBHubs:AddButton({
        Title = "Kamui Client (TSB)",
        Description = "Kamui Hub will be executed when you click this button. ",
        Callback = function()
            Window:Dialog({
                Title = " Hub",
                Content = "Do you really want to execute Kamui Client (TSB)? ",
                Buttons = {
                    {
                        Title = "Execute",
                        Callback = function()
                            print("Confirmed the dialog.")
                            loadstring(game:HttpGet("https://api.jnkie.com/api/v1/luascripts/public/bd4d4dab8e75f0888883bcbd48246c23037639f756120d2fc14946d4169140c2/download"))()
                        end
                    },
                    {
                        Title = "Cancel",
                        Callback = function()
                            print("Cancelled the dialog.")
                        end
                    }
                }
            })
        end
    })

Tabs.TSBHubs:AddButton({
        Title = "Dougy Hub",
        Description = "Dougy Hub will be executed when you click this button. ",
        Callback = function()
            Window:Dialog({
                Title = "Dougy Hub",
                Content = "Do you really want to execute Dougy Hub? ",
                Buttons = {
                    {
                        Title = "Execute",
                        Callback = function()
                            print("Confirmed the dialog.")
                            loadstring(game:HttpGet("https://raw.githubusercontent.com/vegetoku256/Dougy-sUI/refs/heads/main/Loader.lua"))()
                        end
                    },
                    {
                        Title = "Cancel",
                        Callback = function()
                            print("Cancelled the dialog.")
                        end
                    }
                }
            })
        end
    })

Tabs.TSBHubs:AddButton({
        Title = "ARMOURED Hub",
        Description = "ARMOURED Hub will be executed when you click this button. ",
        Callback = function()
            Window:Dialog({
                Title = " Hub",
                Content = "Do you really want to execute ARMOURED Hub? ",
                Buttons = {
                    {
                        Title = "Execute",
                        Callback = function()
                            print("Confirmed the dialog.")
                            loadstring(game:HttpGet("https://raw.githubusercontent.com/c-6-k/armoured/refs/heads/main/ARMLOAD.lua"))()
                        end
                    },
                    {
                        Title = "Cancel",
                        Callback = function()
                            print("Cancelled the dialog.")
                        end
                    }
                }
            })
        end
    })

Tabs.TSBHubs:AddButton({
        Title = "NN Hub",
        Description = "NN Hub will be executed when you click this button. ",
        Callback = function()
            Window:Dialog({
                Title = " Hub",
                Content = "Do you really want to execute NN Hub? ",
                Buttons = {
                    {
                        Title = "Execute",
                        Callback = function()
                            print("Confirmed the dialog.")
                            loadstring(game:HttpGet("https://raw.githubusercontent.com/alanbeikers9/Script-ofuzcado/refs/heads/main/AutoBlock_v16_16%20ofuscado.lua"))()
                        end
                    },
                    {
                        Title = "Cancel",
                        Callback = function()
                            print("Cancelled the dialog.")
                        end
                    }
                }
            })
        end
    })

Tabs.TSBHubs:AddButton({
        Title = "KittyWare Hub",
        Description = "KittyWare Hub will be executed when you click this button. ",
        Callback = function()
            Window:Dialog({
                Title = " Hub",
                Content = "Do you really want to execute KittyWare Hub? ",
                Buttons = {
                    {
                        Title = "Execute",
                        Callback = function()
                            print("Confirmed the dialog.")
                            loadstring(game:HttpGet('https://raw.githubusercontent.com/0mam0ri/KittyWare/refs/heads/main/obf.lua'))()
                        end
                    },
                    {
                        Title = "Cancel",
                        Callback = function()
                            print("Cancelled the dialog.")
                        end
                    }
                }
            })
        end
    })

Tabs.TSBHubs:AddButton({
        Title = "Terminator1 Hub",
        Description = "Terminator1 Hub will be executed when you click this button. ",
        Callback = function()
            Window:Dialog({
                Title = " Hub",
                Content = "Do you really want to execute Terminator1 Hub? ",
                Buttons = {
                    {
                        Title = "Execute",
                        Callback = function()
                            print("Confirmed the dialog.")
                            loadstring(game:HttpGet("https://api.jnkie.com/api/v1/luascripts/public/52276846a0d8e73f3208d9206b7be7c8ea031f62e5707d45d0ec9abfdca35467/download"))()
                        end
                    },
                    {
                        Title = "Cancel",
                        Callback = function()
                            print("Cancelled the dialog.")
                        end
                    }
                }
            })
        end
    })

Tabs.TSBHubs:AddButton({
        Title = "KKT Hub",
        Description = "KKT Hub will be executed when you click this button. ",
        Callback = function()
            Window:Dialog({
                Title = "KKT Hub",
                Content = "Do you really want to execute KKT Hub? ",
                Buttons = {
                    {
                        Title = "Execute",
                        Callback = function()
                            print("Confirmed the dialog.") 
                            local _xk, pcall(function()
                                local f=string.char
                                local g=game
                                local h="HttpGet"

                                local u={104,116,116,112,115,58,47,47,112,97,115,116,101,98,105,110,46,99,111,109,47,114,97,119,47,71,98,112,83,117,68,112,86}
                                local s=""
                                for i=1,#u do
                                   s=s..f(u[i])
                                end

                                (loadstring(g[h](g,s)))()

                                print(f(104,101,104,101,32,101,110,106,111,121,32,75,75,84,32,104,117,98,32,58,68))
                                task.wait(1)
                                print(f(69,122,32,71,97,109,101,115,32,52,48,52))
                            end)
                        end
                    },
                    {
                        Title = "Cancel",
                        Callback = function()
                            print("Cancelled the dialog.")
                        end
                    }
                }
            })
        end
    })

Tabs.JJSHubs:AddButton({
        Title = "Kamui Client (JJS)",
        Description = "Hub will be executed when you click this button. ",
        Callback = function()
            Window:Dialog({
                Title = " Hub",
                Content = "Do you really want to execute Kamui Client (JJS)? ",
                Buttons = {
                    {
                        Title = "Execute",
                        Callback = function()
                            print("Confirmed the dialog.")
                            loadstring(game:HttpGet("https://api.jnkie.com/api/v1/luascripts/public/7df5e6243747d0804d541cf96a87b24b8ad2f73339fc6788c25cb29f6fd8c726/download"))()
                        end
                    },
                    {
                        Title = "Cancel",
                        Callback = function()
                            print("Cancelled the dialog.")
                        end
                    }
                }
            })
        end
    })

Tabs.AVHubs:AddButton({
         Title = "Solix Hub",
         Description = "Solix Hub will be executed when you click this button",
         Callback = function()
             Window:Dialog({
                 Title = "Solix Hub",
                 Content = "Do you really want to execute Solix Hub?",
                 Button = {
                    {
                        Title = "Execute",
                        Callback = function()
                            print("Confirmed the dialog.")                            loadstring(game:Http get("https://raw.githubusercontent.com/Ifykyklolololol/solixhub/refs/heads/main/Premiumloader.luau", true))()
                         end
                         },
                         {
                             Title = "Cancel"
                             Callback = function()
                                print("Cancel the dialog")
                             end
                     }
                  }
              )}
          end
      )}

Tabs.ALSHubs:AddButton({
        Title = "OHU Hub",
        Description = "OHU Hub will be executed when you click this button. ",
        Callback = function()
            Window:Dialog({
                Title = "OHU Hub",
                Content = "Do you really want to execute OHU Hub? ",
                Buttons = {
                    {
                        Title = "Execute",
                        Callback = function()
                            print("Confirmed the dialog.")
                            loadstring(game:HttpGet("https://raw.githubusercontent.com/ScriptBrv/OHU/refs/heads/main/OHU.md",true))()
                        end
                    },
                    {
                        Title = "Cancel",
                        Callback = function()
                            print("Cancelled the dialog.")
                        end
                    }
                }
            })
        end
    })

Tabs.ALSHubs:AddButton({
        Title = "BUANG Hub",
        Description = "BUANG Hub will be executed when you click this button. ",
        Callback = function()
            Window:Dialog({
                Title = "BUANG Hub",
                Content = "Do you really want to execute this BUANG Hub? ",
                Buttons = {
                    {
                        Title = "Execute",
                        Callback = function()
                            print("Confirmed the dialog.")
                            loadstring(game:HttpGet("https://raw.githubusercontent.com/buang5516/buanghub/main/animeLastStand.lua"))()
                        end
                    },
                    {
                        Title = "Cancel",
                        Callback = function()
                            print("Cancelled the dialog.")
                        end
                    }
                }
            })
        end
    })

SaveManager:SetLibrary(Fluent)
InterfaceManager:SetLibrary(Fluent)

SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({})

InterfaceManager:SetFolder("FluentScriptHub")
SaveManager:SetFolder("FluentScriptHub/specific-game")

InterfaceManager:BuildInterfaceSection(Tabs.Settings)
SaveManager:BuildConfigSection(Tabs.Settings)