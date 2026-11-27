import { LightningElement } from 'lwc';

export default class ParentComponent extends LightningElement {
    inputValue='';
    newValue='';

   personalDetails= [
  {
    "_id": "6af0265a694817924ac7910e",
    "index": 0,
    "guid": "0eee8073-04e7-40d2-bfbe-ce90cf8201b6",
    "isActive": true,
    "balance": "$1,016.09",
    "picture": "http://placehold.it/32x32",
    "age": 35,
    "eyeColor": "green",
    "name": "Reynolds Joseph",
    "gender": "male",
    "company": "ZENTURY",
    "email": "reynoldsjoseph@zentury.com",
    "phone": "+1 (952) 445-2657",
    "address": "103 Linden Boulevard, Hendersonville, North Dakota, 5486",
    "about": "Quis tempor culpa proident culpa amet nisi do aliqua minim tempor velit. Consectetur cupidatat veniam dolore ipsum dolore aliquip non sunt id cupidatat in esse. Tempor adipisicing esse tempor sunt ea. Dolor culpa eu culpa ex veniam.\r\n",
    "registered": "2019-11-11T06:28:01 -06:-30",
    "latitude": -16.440772,
    "longitude": 122.032029,
    "tags": [
      "officia",
      "aliqua",
      "sit",
      "mollit",
      "pariatur",
      "labore",
      "elit"
    ],
    "friends": [
      {
        "id": 0,
        "name": "Lila Bird"
      },
      {
        "id": 1,
        "name": "Shelly Orr"
      },
      {
        "id": 2,
        "name": "Helene Mcneil"
      }
    ],
    "greeting": "Hello, Reynolds Joseph! You have 7 unread messages.",
    "favoriteFruit": "banana"
  },
  {
    "_id": "6af0265af57de1a6975f2010",
    "index": 1,
    "guid": "31ba08e9-7d24-40d3-bfc3-d3a8c9f9e83d",
    "isActive": true,
    "balance": "$2,097.12",
    "picture": "http://placehold.it/32x32",
    "age": 26,
    "eyeColor": "green",
    "name": "Gina Mclean",
    "gender": "female",
    "company": "CENTREXIN",
    "email": "ginamclean@centrexin.com",
    "phone": "+1 (995) 523-2371",
    "address": "163 Fleet Street, Rushford, Kentucky, 5142",
    "about": "Nostrud pariatur occaecat minim laboris cillum occaecat cupidatat velit exercitation. Occaecat magna elit anim duis veniam ut Lorem esse id labore. Adipisicing anim dolor tempor in eu enim proident sunt fugiat excepteur quis id cillum. Reprehenderit aute exercitation incididunt nulla non cillum consectetur labore occaecat ex minim non velit. Quis in eu consectetur veniam quis anim aute adipisicing voluptate ipsum voluptate culpa incididunt. Sunt minim aliquip ut laboris id commodo ullamco.\r\n",
    "registered": "2024-09-09T12:40:40 -06:-30",
    "latitude": -47.694933,
    "longitude": 127.566139,
    "tags": [
      "proident",
      "esse",
      "nisi",
      "voluptate",
      "labore",
      "dolore",
      "tempor"
    ],
    "friends": [
      {
        "id": 0,
        "name": "Kristen Hopper"
      },
      {
        "id": 1,
        "name": "Marina Talley"
      },
      {
        "id": 2,
        "name": "Nixon Kennedy"
      }
    ],
    "greeting": "Hello, Gina Mclean! You have 2 unread messages.",
    "favoriteFruit": "apple"
  },];

    updateValue(event){
        alert("value changed");
        
    }
    showNewValue(event){
        this.newValue=event.target.value;
    }
}