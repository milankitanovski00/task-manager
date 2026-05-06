# Objasnjenje

## Storage

> Da li se mapping čuva u storage? <br>
> DA — UVEK <br>
> sve što je definisano na nivou contract-a → ide u storage <br>
> NE pišeš storage eksplicitno za state varijable <br>
> podrazumevano su u storage-u

> Kako da znaš šta ide u storage? <br>
> Pravilo: Ako je deklarisano VAN funkcije - to je storage (trajni podaci) <br>
> Ako je UNUTAR funkcije - onda moraš da napišeš: `storage` ili `memory`

> U ovom kodu, storage je: <br>
> mapping(address => Task[]) public userTasks;

## Objasnjenje koda

### Create funkcija

```
    // Create (calldata → memory → storage)
    function createTask(string calldata _title) external {
        Task memory newTask = Task({
            title: _title,
            completed: false,
            createdAt: block.timestamp
       });

        userTasks[msg.sender].push(newTask);

        emit TaskCreated(msg.sender, userTasks[msg.sender].length - 1, _title);
    }
```

`calldata` = input podatak (read-only, najjeftiniji) <br>
`external` = poziva se spolja (jeftinije nego public) <br>

1. Kreiranje objekta (memory)

```
Task memory newTask = Task({
    title: _title,
    completed: false,
    createdAt: block.timestamp
});
```

praviš privremeni objekat u memory:

- `title` dolazi iz `calldata`
- `completed` = false (nov task)
- `createdAt` = trenutno vreme

ovo još NIJE upisano na blockchain

2. Upis u storage

```
userTasks[msg.sender].push(newTask);
```

`msg.sender` = ko poziva funkciju <br>
`userTasks` = mapping u storage-u <br>
`.push()` = dodaje task u trajni niz

ovde se podatak trajno čuva na blockchain-u

## Update funkcija

```
   function updateTask(uint256 _index, string calldata newTitle) external validIndex(_index) {
        Task storage task = userTasks[msg.sender][_index];
        task.title = newTitle;

        emit TaskUpdated(msg.sender, _index, newTitle);
    }
```

prima index task-a <br>
prima novi naslov <br>
`external` → zove se spolja <br>
`calldata` → jeftin input <br>
`validIndex(_index)` → proverava da task postoji <br>

<br>

1. STORAGE REFERENCA (NAJBITNIJE)

```
Task storage task = userTasks[msg.sender][_index];
```

ovo NE pravi kopiju <br>
ovo je direktna referenca na blockchain podatak

task = pravi task u storage-u

2. IZMENU VRŠIŠ DIREKTNO

```
task.title = newTitle;
```

menjaš stvarni podatak u storage-u

3. Sta bi bilo pogresno?

Koristiti Memory umesto storage

```
Task memory task = userTasks[msg.sender][_index];
task.title = newTitle;
```

Ako koristiš memory, menjaš kopiju i ne upisuješ na blockchain.

> Ovo radi:<br>
> uzme podatak iz storage <br>
> napravi kopiju u memory <br>
> menja kopiju <br>
> funkcija se završi → kopija nestaje

original u storage ostaje nepromenjen

> Kada SE koristi memory? <br>
>
> 1. Kada samo čitaš podatke
> 2. Kada praviš novi objekat
> 3. Kada želiš “snapshot” (kopiju) - obrada podataka, privremene izmene, računanje

## ToggleTask funkcija

Menja stanje taska. Ako je completed = `false` → postaje `true`. Ako je `true` → postaje `false`.

```
    function toggleTask(uint256 _index) external validIndex(_index) {
        Task storage task = userTasks[msg.sender][_index];
        task.completed = !task.completed;
    }
```

1. Storage referenca (NAJBITNIJE)

```
Task storage task = userTasks[msg.sender][_index];
```

uzima task iz storage-a <br>
NE kopira ga <br>
pravi referencu na pravi podatak

2. Menjanje completedu false/true

```
task.completed = !task.completed;
```

! = negacija <br>
true → false <br>
false → true

menja stanje
