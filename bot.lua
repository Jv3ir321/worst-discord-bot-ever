local discordia = require('discordia')
local json = require('json')
local io = require('io')

local client = discordia.Client()
local token = os.getenv("DISCORD_TOKEN")

local DATA_FILE = "bot_data.json"
local db = {}

local function load_data()
    local file = io.open(DATA_FILE, "r")
    if file then
        local content = file:read("*a")
        file:close()
        db = json.decode(content) or {}
    else
        db = { user = {}, notes = {} }
    end
end

local function save_data()
    local file = io.open(DATA_FILE, "w")
    if file then
        file:write(json.encode(db))
        file:close()
    end
end

load_data()

client:on('ready', function()
    print(string.format('Logged in as %s', client.user.username))
end
)


client:on('messageCreate', function(message)
    if message.author.bot then
        return
    end

    local content = message.content
    local author_id = message.author.id

    if not db.user[author_id] then
        db.user[author_id] = { balance = 100 }
        save_data()
    end

    if content:sub(1, 1) == "!" then
        local command, args = content:match("^!(%w+)%s*(.*)")

        if command == "wallet" then
            local bal = db.user[author_id].balance
            message:reply(string.format("Tienes **$%d** balance en tu cartera", bal))
        elseif command == "work" then
            math.randomseed(os.time())
            local reward = math.random(10, 50)
            message:reply(string.format("Ha ganado **$%s** dinero!", reward))
            db.user[author_id].balance = db.user[author_id].balance + reward
        elseif command == "nota" then
            if args == "" then
                message:reply(string.format("Uso: `!nota <texto> para guardar un recordatorio."))
            else
                db.notes[author_id] = args
                save_data()
                message:reply("Nota guardada con exito!")
            end
        elseif command == "vernota" then
            local nota = db.notes[author_id]
            if nota then
                message:reply(string.format("Tu nota guardada es: \"%s\"", nota))
            else
                message:reply("No tienes ninguna nota guardada!")
            end
        end
    end
end)

client:run('Bot ' .. token)
