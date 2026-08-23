# BEIM
Base Entities IMproved

A content pack for [VoxelCore](https://github.com/MihailRis/voxelcore)
and [Neutron](https://github.com/Xertis/Neutron-Server)

## О паке

Добавляет плавные клиентские анимации для предметов, когда их выбрасываешь,
а также исправляет отображение предмета (не блока) в руках у другого игрока

Работает только на серверах VoxelCore с Neutron (не в одиночной игре)

На моменти написания этого текста работает на версиях движка [этого](https://github.com/MihailRis/voxelcore/commit/f62e5a880d303130390e14295ea1ef8fe496217c) коммита и новее

Скачать VoxelCore этого коммита:
[Linux](https://github.com/MihailRis/voxelcore/actions/runs/32651581745)
[Windows](https://github.com/MihailRis/voxelcore/actions/runs/32651581697)

И на [этой](https://github.com/Xertis/Neutron-Server/commit/fed4c94b4929b55ccfd74748541d9cadbab1fd64) версии Neutron-Server
И на [этой](https://github.com/Xertis/Neutron-Client/commit/34b645b318a7877f7c04057e4ee8152c4e3d3256) версии Neutron-Client

## Установка

Стандартная установка контент пака для сервера Neutron:
1) кладём распакованный архив в папку res/content/ на сервере
2) и в ~/.config/voxelcore/ на клиенте
3) если сервер уже имеет мир - можно либо изменить packs.list, добавив туда beim
либо можно просто пересоздать мир
4) удалить base_entities, т.к. он будет конфликтовать

