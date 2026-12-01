-- =====================================================================
-- saveLib.lua — xiDatabase: armazenamento chave/valor persistente (SQLite)
-- Reconstruído em Lua aberto a partir do bytecode original (mesmo comportamento).
--
-- Banco: ":/mstu_database.db" (MTA/server/mods/deathmatch/databases/global/)
-- Tabela "xidatabase" com colunas `parent`, `key`, `value` (value = JSON).
--
-- Uso:
--   local db = xiDatabase()                 -- conecta e carrega a tabela padrão
--   db:set(parent, key, value)              -- grava (value nil = apaga)
--   db:get(parent, key)                     -- lê um valor (false se não houver)
--   db:rawget([parent [, key]])             -- acesso direto ao cache em memória
-- =====================================================================

xiDatabase = {}
xiDatabase.__index = xiDatabase
setmetatable(xiDatabase, xiDatabase)

-- xiDatabase()            -> xiDatabase.init()
-- xiDatabase(conn, nome)  -> xiDatabase.new(conn, nome)
function xiDatabase.__call(self, ...)
    local args = { ... }
    if #args == 0 then
        return self.init()
    else
        return self.new(unpack(args))
    end
end

function xiDatabase.init()
    local columns = {
        { "parent", "VARCHAR(255)" },
        { "key", "VARCHAR(255)" },
        { "value", "TEXT DEFAULT ''" },
    }
    local table_name = "xidatabase"
    local query = "CREATE TABLE IF NOT EXISTS `??`("
    for index, column in pairs(columns) do
        query = query .. "`" .. column[1] .. "` " .. column[2]
        if #columns == index then
            query = query .. ");"
        else
            query = query .. ","
        end
    end

    local db_type, db_path = "sqlite", ":/mstu_database.db"
    local connection = dbConnect(db_type, db_path)
    if not connection then
        return error("xiDatabase.init - Cannot connect to database.")
    else
        dbExec(connection, query, table_name)
    end
    return xiDatabase(connection, table_name)
end

function xiDatabase.new(connection, table_name)
    local self = setmetatable({}, xiDatabase)
    self.connection = connection
    self.table_name = table_name
    self.storage = {}

    local query = dbQuery(self.connection, "SELECT * FROM `??`", self.table_name)
    if query then
        local result, num_rows = dbPoll(query, -1)
        if result and num_rows > 0 then
            for _, row in pairs(result) do
                local parent = tostring(row.parent)
                if not self.storage[parent] then
                    self.storage[parent] = {}
                end
                local key, value = tostring(row.key), tostring(row.value)
                if key and value then
                    self.storage[parent][key] = fromJSON(value)
                end
            end
        end
        return self
    end
    return error("xiDatabase.new - Cannot load database with table name: " .. self.table_name)
end

function xiDatabase:set(parent, key, value)
    if parent and key then
        parent, key = tostring(parent), tostring(key)
        if not self.storage[parent] then
            self.storage[parent] = {}
        end
        -- valor igual ao atual (exceto tabelas): nada a gravar
        if type(value) ~= "table" and value == self.storage[parent][key] then
            return true
        end
        self.storage[parent][key] = value
        dbExec(self.connection, "DELETE FROM `??` WHERE `parent`=? AND `key`=?;", self.table_name, parent, key)
        if value ~= nil then
            dbExec(self.connection, "INSERT INTO `??`(`parent`,`key`,`value`) VALUES (?,?,?);", self.table_name, parent, key, toJSON(value))
        end
        return true
    end
    return false
end

function xiDatabase:rawget(parent, key)
    if parent == nil then
        return self.storage
    elseif key == nil then
        return self.storage[tostring(parent)]
    end
    parent = tostring(parent)
    if not self.storage[parent] then
        return false
    end
    return self.storage[parent][tostring(key)]
end

function xiDatabase:get(parent, key)
    if parent and key then
        parent = tostring(parent)
        if not self.storage[parent] then
            return false
        end
        return self.storage[parent][tostring(key)]
    end
    return false
end
