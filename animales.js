/* Catálogo de peluditos — Adopción Huellita Feliz
   Para agregar o cambiar un animal edita este archivo y nada más.
   Campos:
   - id: identificador corto (sin espacios).
   - nombre: nombre que se muestra. Si "provisional" es true, el sitio indica que el nombre lo puso la fundación mientras llega su familia.
   - especie: "perro" | "gato".
   - grupo: true cuando la ficha es una camada o pareja (varios animales en una foto).
   - cantidad: número de animales en el grupo (solo si grupo es true).
   - edad: texto libre ("2 meses", "1 año").
   - sexo: "hembra" | "macho" | "" (vacío si no se sabe aún).
   - tamano: tamaño adulto estimado ("pequeño" | "mediano" | "grande").
   - salud: estado de salud en una frase.
   - foto: ruta de la imagen principal (img/XX.webp, 800x1000).
   - video: ruta de un video corto (opcional), con "poster" como imagen de portada.
   - descripcion: una o dos frases sobre su carácter.
   - tags: filtros del catálogo: "perro", "gato", "cachorro", "pequeno", "grupo".
   - disponible: false para ocultarlo del catálogo sin borrarlo (ya adoptado, reservado).
*/
window.ANIMALES = [
  { id: 'princesa', nombre: 'Princesa', provisional: false, especie: 'perro', edad: '3 meses', sexo: 'hembra', tamano: 'mediano',
    salud: 'Desparasitada y con primera vacuna.', foto: 'img/10.webp',
    descripcion: 'Juiciosa y cariñosa. Nadie ha preguntado por ella y lo único que quiere es una cama con alguien al lado.',
    tags: ['perro', 'cachorro'], disponible: true },

  { id: 'nube', nombre: 'Nube', provisional: true, especie: 'perro', edad: '2 meses', sexo: '', tamano: 'mediano',
    salud: 'Desparasitada y con primera vacuna.', foto: 'img/01.webp',
    descripcion: 'Blanca con una mancha café en el ojo. Observadora y tranquila; se sienta a mirar antes de lanzarse a jugar.',
    tags: ['perro', 'cachorro'], disponible: true },

  { id: 'carbon', nombre: 'Carbón', provisional: true, especie: 'perro', edad: '2 meses', sexo: '', tamano: 'mediano',
    salud: 'Desparasitado y con primera vacuna.', foto: 'img/02.webp',
    descripcion: 'Negro de pies a cabeza y dormilón profesional. Se deja cargar sin protestar.',
    tags: ['perro', 'cachorro'], disponible: true },

  { id: 'tango', nombre: 'Tango', provisional: true, especie: 'perro', edad: '2 meses', sexo: '', tamano: 'mediano',
    salud: 'Desparasitado y con primera vacuna.', foto: 'img/07.webp',
    descripcion: 'Café con máscara negra y mirada de cachorro grande. Curioso, le gusta olerlo todo.',
    tags: ['perro', 'cachorro'], disponible: true },

  { id: 'miel', nombre: 'Miel', provisional: true, especie: 'perro', edad: '2 meses', sexo: '', tamano: 'mediano',
    salud: 'Desparasitada y con primera vacuna.', foto: 'img/08.webp',
    descripcion: 'Color miel, orejas caídas y cero drama cuando la cargan. Ideal para una familia con niños.',
    tags: ['perro', 'cachorro'], disponible: true },

  { id: 'coco-nela', nombre: 'Coco y Nela', provisional: true, especie: 'perro', grupo: true, cantidad: 2, edad: '2 meses', sexo: '', tamano: 'mediano',
    salud: 'Desparasitados y con primera vacuna.', foto: 'img/05.webp',
    descripcion: 'Hermanos inseparables: uno blanco con café y otro tricolor. Se pueden adoptar juntos o por separado.',
    tags: ['perro', 'cachorro', 'grupo'], disponible: true },

  { id: 'camada-guacal', nombre: 'Camada del guacal', provisional: true, especie: 'perro', grupo: true, cantidad: 5, edad: '2 meses', sexo: '', tamano: 'mediano',
    salud: 'Desparasitados y con primera vacuna.', foto: 'img/03.webp',
    descripcion: 'Cinco cachorros tricolores rescatados juntos. Cada uno busca su propia familia.',
    tags: ['perro', 'cachorro', 'grupo'], disponible: true },

  { id: 'camada-manchas', nombre: 'Camada de las manchas', provisional: true, especie: 'perro', grupo: true, cantidad: 4, edad: '6 semanas', sexo: '', tamano: 'mediano',
    salud: 'Desparasitados. Vacunas al cumplir los 2 meses.', foto: 'img/04.webp',
    descripcion: 'Todavía duermen en pila. Se entregan al cumplir dos meses; puedes reservar desde ya.',
    tags: ['perro', 'cachorro', 'grupo'], disponible: true },

  { id: 'camada-rojiza', nombre: 'Camada recién nacida', provisional: true, especie: 'perro', grupo: true, cantidad: 3, edad: '3 semanas', sexo: '', tamano: 'mediano',
    salud: 'Con su mamá. Desparasitación y vacunas a partir de los 2 meses.', foto: 'img/06.webp',
    video: 'img/camada.mp4', poster: 'img/camada-poster.webp',
    descripcion: 'Tres cachorros café y negro que apenas abren los ojos. Se entregan cuando cumplan dos meses.',
    tags: ['perro', 'cachorro', 'grupo'], disponible: true }
];
