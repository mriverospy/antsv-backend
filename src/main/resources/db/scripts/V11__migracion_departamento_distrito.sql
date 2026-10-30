--Creacion de tabla departamento/Migracion

CREATE TABLE departamento (
	id serial4 NOT NULL,
	descripcion varchar(255) NOT NULL,
	codigo_departamento varchar(4) NOT NULL,
	orden int4 NULL,
	estado bool DEFAULT true NOT NULL,
	created_at timestamp NULL,
	updated_at timestamp NULL,
	CONSTRAINT departamentos_codigo_key UNIQUE (codigo_departamento),
	CONSTRAINT departamentos_descripcion_key UNIQUE (descripcion),
	CONSTRAINT departamentos_pkey PRIMARY KEY (id)
);
CREATE INDEX departamentos_descripcion_idx ON public.departamento USING btree (descripcion);

--Migracion de datos(Departamento)
INSERT INTO departamento (id,descripcion,codigo_departamento,orden,estado,created_at,updated_at) VALUES
	 (100,'Extranjero','100',NULL,false,'2011-06-22 16:04:23.000','2011-06-22 16:04:23.000'),
	 (99,'Territorio Nacional','99',NULL,true,'2011-05-23 09:08:18.000','2011-06-14 16:37:59.000'),
	 (20,'Capital','00',0,true,'2009-11-26 12:25:36.627','2009-11-26 12:25:36.627'),
	 (1,'Concepción','01',1,true,'2009-11-26 12:25:36.543','2009-11-26 12:25:36.543'),
	 (2,'San Pedro','02',2,true,'2009-11-26 12:25:36.553','2009-11-26 12:25:36.553'),
	 (3,'Cordillera','03',3,true,'2009-11-26 12:25:36.558','2009-11-26 12:25:36.558'),
	 (4,'Guairá','04',4,true,'2009-11-26 12:25:36.562','2009-11-26 12:25:36.562'),
	 (5,'Caaguazú','05',5,true,'2009-11-26 12:25:36.567','2009-11-26 12:25:36.567'),
	 (6,'Caazapá','06',6,true,'2009-11-26 12:25:36.571','2009-11-26 12:25:36.571'),
	 (7,'Itapúa','07',7,true,'2009-11-26 12:25:36.576','2009-11-26 12:25:36.576');
INSERT INTO departamento (id,descripcion,codigo_departamento,orden,estado,created_at,updated_at) VALUES
	 (8,'Misiones','08',8,true,'2009-11-26 12:25:36.581','2009-11-26 12:25:36.581'),
	 (9,'Paraguarí','09',9,true,'2009-11-26 12:25:36.586','2009-11-26 12:25:36.586'),
	 (10,'Alto Paraná','10',10,true,'2009-11-26 12:25:36.590','2009-11-26 12:25:36.590'),
	 (11,'Central','11',11,true,'2009-11-26 12:25:36.595','2009-11-26 12:25:36.595'),
	 (12,'Ñeembucú','12',12,true,'2009-11-26 12:25:36.599','2009-11-26 12:25:36.599'),
	 (13,'Amambay','13',13,true,'2009-11-26 12:25:36.604','2009-11-26 12:25:36.604'),
	 (14,'Canindeyú','14',14,true,'2009-11-26 12:25:36.609','2009-11-26 12:25:36.609'),
	 (15,'Presidente Hayes','15',15,true,'2009-11-26 12:25:36.613','2009-11-26 12:25:36.613'),
	 (17,'Alto Paraguay','17',17,true,'2009-11-26 12:25:36.622','2009-11-26 12:25:36.622'),
	 (16,'Boquerón','16',16,true,'2009-11-26 12:25:36.618','2009-11-26 12:25:36.618');



-- Sincronizar la secuencia después de insertar IDs explícitos.
SELECT setval(pg_get_serial_sequence('public.departamento', 'id'), (SELECT MAX(id) FROM public.departamento));

--Creacion de tabla Distrito/Migracion
CREATE TABLE distrito (
	id serial4 NOT NULL,
	departamento_id int4 NULL,
	descripcion varchar(255) NOT NULL,
	address varchar(255) NULL,
	latitude float8 NULL,
	longitude float8 NULL,
	gmaps bool NULL,
	estado bool DEFAULT true NULL,
	codigo_distrito varchar(4) NULL,
	CONSTRAINT distrito_pkey PRIMARY KEY (id),
	CONSTRAINT distrito_fk FOREIGN KEY (departamento_id) REFERENCES public.departamento(id)
);
CREATE EXTENSION IF NOT EXISTS pg_trgm;
CREATE INDEX idx_trgm_descripcion ON public.distrito USING gin (descripcion gin_trgm_ops);
CREATE INDEX distrito_departamento_id_idx ON public.distrito USING btree (departamento_id);
CREATE INDEX distrito_descripcion_idx ON public.distrito USING btree (descripcion);


--Migracion de datos Distrito
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (1,'Concepción','',NULL,NULL,NULL,false,NULL),
	 (2,'Costa Pucú','',-23.949469,-56.366472,NULL,false,NULL),
	 (2,'Panchito López','',0.0,0.0,NULL,false,NULL),
	 (2,'Rosario','',-24.4281,-57.1137,NULL,false,NULL),
	 (3,'Cordillera','',NULL,NULL,NULL,false,NULL),
	 (4,'Eugenio A. Garay','',-25.915,-56.181,NULL,false,NULL),
	 (4,'Guairá','',NULL,NULL,NULL,false,NULL),
	 (5,'Tacuacorá','',0.0,0.0,NULL,false,NULL),
	 (1,'Belén','',-23.4656552145955,-57.2642587142944,NULL,true,'02'),
	 (1,'Loreto','',-23.2768654130381,-57.3243433227539,NULL,true,'04');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (1,'San Lázaro','',-22.1051298206402,-57.9632072883606,NULL,true,'06'),
	 (1,'San Carlos del Apa','',-22.2464025838985,-57.289924661377,true,true,'05'),
	 (1,'Yby Yaú','',-22.9580125003206,-56.536547170639,NULL,true,'07'),
	 (1,'Azotey','',-23.3146612843174,-56.4880513121948,true,true,'08'),
	 (1,'Sargento José Félix López','',NULL,NULL,NULL,true,'09'),
	 (1,'San Alfredo','',NULL,NULL,NULL,true,'10'),
	 (1,'Vallemí','',-22.1570602538096,-57.9509156858444,NULL,true,'58'),
	 (2,'Antequera','',-24.0845861018376,-57.2004598234176,NULL,true,'02'),
	 (2,'Choré','',-24.1857825551155,-56.5803524219513,NULL,true,'03'),
	 (2,'General Elizardo Aquino','',-24.4397237187868,-56.9014433227539,NULL,true,'04');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (2,'Itacurubí del Rosario','',-24.5376706038762,-56.8260175532341,NULL,true,'05'),
	 (2,'Lima','',-23.8858367255673,-56.4835101852417,NULL,true,'06'),
	 (2,'Nueva Germania','',-23.8972217916249,-56.5640928928375,NULL,true,'07'),
	 (2,'San Estanislao','',-24.6638510027224,-56.4495853782654,NULL,true,'08'),
	 (2,'San Pablo','',-24.1041154535191,-56.8642238571167,NULL,true,'09'),
	 (2,'Unión','',-24.8096722248588,-56.5216825714111,NULL,true,'11'),
	 (2,'25 de Diciembre','',-24.8140142426691,-56.727636441803,NULL,true,'12'),
	 (2,'Villa del Rosario','',-24.4225264729892,-57.1141732910156,NULL,true,'13'),
	 (2,'Yataity del Norte','',-24.8457950289235,-56.3546008148193,NULL,true,'15'),
	 (2,'Santa Rosa del Aguaray','',-23.8056614956565,-56.5032858306885,NULL,true,'18');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (2,'Yrybucuá','',-24.4797710475768,-56.0843441375732,NULL,true,'19'),
	 (2,'Liberación','',NULL,NULL,NULL,true,'20'),
	 (2,'Cruce Liberación','',-24.1906055798234,-56.4353942871093,NULL,false,NULL),
	 (3,'Altos','',-25.26222989476,-57.2511898597717,NULL,true,'02'),
	 (3,'Arroyos y Esteros','',-25.0567076513993,-57.0975240966034,NULL,true,'03'),
	 (3,'Atyrá','',-25.2830403101563,-57.1725943915405,NULL,true,'04'),
	 (3,'Caraguatay','',-25.2384267859721,-56.8280477962952,NULL,true,'05'),
	 (3,'Emboscada','',-25.1225945668997,-57.3544692698364,NULL,true,'06'),
	 (3,'Eusebio Ayala','',-25.3860811868368,-56.9638000013275,NULL,true,'07'),
	 (3,'Isla Pucú','',-25.3096962040966,-56.9017873981171,NULL,true,'08');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (3,'Itacurubí de la Cordillera','',-25.4630740734299,-56.8497378452301,NULL,true,'09'),
	 (3,'Juan de Mena','',-24.9542867292637,-56.7643991851807,NULL,true,'10'),
	 (3,'Loma Grande','',-25.1779806630375,-57.2312704391479,NULL,true,'11'),
	 (3,'Nueva Colombia','',-25.1868932525322,-57.3055155727386,NULL,true,'13'),
	 (3,'Piribebuy','',-25.4681703005394,-57.0368015846252,NULL,true,'14'),
	 (3,'1º de Marzo','',-25.1534967353237,-56.9283562698364,NULL,true,'15'),
	 (3,'San Bernardino','',-25.2668983443435,-57.3228757354736,NULL,true,'16'),
	 (3,'Santa Elena','',-25.4146189740365,-56.7971942962646,NULL,true,'17'),
	 (3,'Tobatí','',-25.2667403609736,-57.0853690357208,NULL,true,'18'),
	 (3,'Valenzuela','',-25.5913999326653,-56.8714818696976,NULL,true,'19');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (4,'Villarrica','',-25.7817676260247,-56.4486121322632,NULL,true,'01'),
	 (4,'Borja','',-25.9522948863657,-56.4968703888855,NULL,true,'02'),
	 (4,'Mauricio José Troche','',-25.6187808596356,-56.2761714351654,NULL,true,'03'),
	 (4,'Coronel Martínez','',-25.7600878068071,-56.6171622989197,NULL,true,'04'),
	 (4,'Félix Pérez Cardozo','',-25.7492069432761,-56.5215034629211,NULL,true,'05'),
	 (4,'Independencia','',-25.6888791727514,-56.2630961971283,NULL,true,'07'),
	 (4,'Itapé','',-25.8505655287137,-56.6161570846558,NULL,true,'08'),
	 (4,'Iturbe','',-26.0572964500498,-56.4859464123726,NULL,true,'09'),
	 (4,'José Fassardi','',-25.9863840841798,-56.128708555603,NULL,true,'10'),
	 (4,'Mbocayaty','',-25.7161815576921,-56.4082590316772,NULL,true,'11');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (4,'Natalicio Talavera','',-25.6542087203272,-56.307129108429,NULL,true,'12'),
	 (4,'Ñumí','',-25.9471172409691,-56.329661113739,NULL,true,'13'),
	 (4,'San Salvador','',-25.943440269755,-56.4708261203766,NULL,true,'14'),
	 (4,'Yataity','',-25.68627322188,-56.4655914894104,NULL,true,'15'),
	 (4,'Paso Yobai','',-25.7213720895592,-56.0013215026855,NULL,true,'17'),
	 (4,'Tebicuary','',-25.8419159204809,-56.5053771436214,NULL,true,'18'),
	 (5,'Coronel Oviedo','',-25.4661558143126,-56.4501416931153,NULL,true,'01'),
	 (5,'Caaguazú','',-25.4612533974093,-56.0170813941955,NULL,true,'02'),
	 (5,'Carayaó','',-25.200188309663,-56.4009763240814,NULL,true,'03'),
	 (5,'Santa Rosa del Mbutuy','',-24.9803129069917,-56.2571738796235,NULL,true,'05');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (5,'Dr. Juan Manuel Frutos','',-25.3830764273536,-55.8316850608826,NULL,true,'06'),
	 (5,'Repatriación','',-25.5374273491956,-55.9920140873108,NULL,true,'07'),
	 (5,'Nueva Londres','',-25.4048058029342,-56.5489481375732,NULL,true,'08'),
	 (5,'San José de los Arroyos','',-25.5353822364657,-56.737481439209,NULL,true,'10'),
	 (5,'San Joaquín','',-25.0294470601483,-56.0434125396729,NULL,true,'09'),
	 (5,'Yhú','',-25.0620672675721,-55.9229837936401,NULL,true,'11'),
	 (5,'R.I. 3 Corrales','',-25.3402309104086,-56.1920852936706,NULL,true,'13'),
	 (5,'Raúl Arsenio Oviedo','',-25.1965537020804,-55.6043813809814,NULL,true,'14'),
	 (5,'José Domingo Ocampos','',-25.4123454095742,-55.4298877513428,NULL,true,'15'),
	 (5,'Mariscal Francisco Solano López','',-25.2412603159349,-55.0746019616241,NULL,true,'16');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (5,'La Pastora','',-25.2486236936074,-56.5379463119507,NULL,true,'17'),
	 (5,'3 de Febrero','',-25.3043394003177,-55.7286522407531,NULL,true,'18'),
	 (5,'Simón Bolívar','',-25.0533240535437,-56.3258847503662,NULL,true,'19'),
	 (5,'Vaquería','',-24.9996840019891,-55.8218287460327,NULL,true,'20'),
	 (5,'Nueva Toledo','',NULL,NULL,NULL,true,'22'),
	 (6,'Caazapá','',-26.1986522768875,-56.3695591217041,NULL,true,'01'),
	 (6,'Abaí','',-26.0375120787105,-55.9481837936402,NULL,true,'02'),
	 (6,'Caazapá','',NULL,NULL,NULL,false,NULL),
	 (7,'Itapúa','',NULL,NULL,NULL,false,NULL),
	 (8,'Villa Permanente','',-27.3839,-56.8247,NULL,false,NULL);
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (8,'Misiones','',NULL,NULL,NULL,false,NULL),
	 (9,'Isla Alta','',-26.246697,-56.771421,NULL,false,NULL),
	 (9,'Paraguarí','',NULL,NULL,NULL,false,NULL),
	 (2,'General Isidoro Resquín','',-24.0630824424262,-56.4501894973755,NULL,true,'14'),
	 (10,'Juan León Mallorquín','',-25.422462,-55.261188,NULL,false,NULL),
	 (10,'San Antonio','',-25.788145,-55.331383,NULL,false,NULL),
	 (10,'Alto Paraná','',NULL,NULL,NULL,false,NULL),
	 (11,'Caacupe Mí','',0.0,0.0,NULL,false,NULL),
	 (6,'Dr. Moisés S. Bertoni','',-26.3584614441488,-56.4855538253784,NULL,true,'04'),
	 (6,'Maciel','',-26.1821679279477,-56.4730743068848,NULL,true,'06');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (6,'San Juan Nepomuceno','',-26.1132881688719,-55.9390142460633,NULL,true,'07'),
	 (6,'Tavaí','',-26.4708038379469,-56.3620094498291,NULL,true,'08'),
	 (6,'Fulgencio Yegros','',-26.4557221125589,-56.4039250793457,NULL,true,'09'),
	 (6,'Yuty','',-26.6146876757263,-56.2471564087372,NULL,true,'10'),
	 (6,'3 de Mayo','',NULL,NULL,NULL,true,'11'),
	 (7,'Encarnación','',-27.3388008487575,-55.8651680397033,NULL,true,'01'),
	 (7,'Bella Vista','',-27.0509134676802,-55.5706604168244,NULL,true,'02'),
	 (7,'Cambyretá','',-27.3569794330216,-55.7655029296875,NULL,true,'03'),
	 (7,'Capitán Miranda','',-27.2159381237809,-55.8004024570389,NULL,true,'05'),
	 (7,'Nueva Alborada','',-27.269530475819,-55.6802009960174,NULL,true,'06');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (7,'Carmen del Paraná','',-27.2195924149739,-56.1585363558197,NULL,true,'07'),
	 (7,'Coronel Bogado','',-27.1625239857701,-56.2427047407227,NULL,true,'08'),
	 (7,'Carlos Antonio López','',-26.3953869557379,-54.7550011745606,NULL,true,'09'),
	 (7,'Natalio','',-26.7565375620049,-55.1405020370483,NULL,true,'10'),
	 (7,'Fram','',-27.0970247307206,-56.0171587142944,NULL,true,'11'),
	 (7,'General Delgado','',-27.0892483487448,-56.5255609325409,NULL,true,'13'),
	 (7,'Hohenau','',-27.0818865117077,-55.6481255317688,NULL,true,'14'),
	 (7,'Jesús','',-27.0558934324499,-55.7411704864502,NULL,true,'15'),
	 (7,'José Leandro Oviedo','',-26.7423335736104,-56.278393119049,NULL,true,'16'),
	 (7,'Obligado','',-27.0563894709662,-55.6278259841919,NULL,true,'17');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (7,'San Cosme y Damián','',-27.3165446433805,-56.3310202354431,NULL,true,'19'),
	 (7,'San Pedro del Paraná','',-26.8383786592376,-56.2101609325409,NULL,true,'20'),
	 (7,'San Rafael del Paraná','',-26.6583860425317,-54.9332878227234,NULL,true,'21'),
	 (7,'Trinidad','',-27.1277034747888,-55.7083574920654,NULL,true,'22'),
	 (7,'Edelira','',-26.7643416085665,-55.2786392936707,NULL,true,'23'),
	 (7,'Tomás Romero Pereira','',-26.5338344135187,-55.2617443730164,NULL,true,'24'),
	 (7,'Alto Verá','',-26.7529682808015,-55.7674174017944,NULL,true,'25'),
	 (7,'La Paz','',-26.9914883355273,-55.8923833862304,NULL,true,'26'),
	 (7,'San Juan del  Paraná','',-27.2896065861489,-55.9377019470215,NULL,true,'28'),
	 (7,'Pirapó','',-26.8585926284384,-55.5453769577026,NULL,true,'29');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (7,'Itapúa Poty','',-26.6319974215448,-55.5212890899658,NULL,true,'30'),
	 (8,'San Juan Bautista','',-26.6708347307899,-57.1356007036132,NULL,true,'01'),
	 (8,'Ayolas','',-27.3861482577578,-56.8277040740967,NULL,true,'02'),
	 (8,'San Ignacio','',-26.8868608286847,-57.0279266084594,NULL,true,'03'),
	 (8,'San Patricio','',-26.9702730434972,-56.8263319655456,NULL,true,'05'),
	 (8,'Santa María','',-26.7818256504565,-56.9416425079346,NULL,true,'06'),
	 (8,'Santa Rosa','',-26.8836789501841,-56.853871661377,NULL,true,'07'),
	 (8,'Santiago','',-27.1415023868511,-56.7665264712334,NULL,true,'08'),
	 (8,'Villa Florida','',-26.4062018973496,-57.1301077407837,NULL,true,'09'),
	 (8,'Yabebyry','',-27.3797912435069,-57.1662022055626,NULL,true,'10');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (9,'Acahay','',-25.9095899296652,-57.1143580053101,NULL,true,'02'),
	 (9,'Caapucú','',-26.231193666258,-57.1826786931152,NULL,true,'03'),
	 (10,'Ciudad del Este','',-25.4967998339119,-54.6825175238648,NULL,true,'01'),
	 (9,'Carapeguá','',-25.7625997977702,-57.2480929828033,NULL,true,'05'),
	 (9,'Escobar','',-25.6433254292071,-57.0374427473602,NULL,true,'06'),
	 (9,'La Colmena','',-25.8828553792912,-56.835622883606,NULL,true,'07'),
	 (9,'Pirayú','',-25.4843595247894,-57.2347153915405,NULL,true,'09'),
	 (9,'Quiindy','',-25.9736841249012,-57.2312631507874,NULL,true,'10'),
	 (9,'Quyquyhó','',-26.2295887230723,-56.9901149841309,NULL,true,'11'),
	 (9,'Sapucai','',-25.6683457203691,-56.9517793571472,NULL,true,'13');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (9,'Tebicuary-mí','',-25.9149176008147,-56.6752020370483,NULL,true,'14'),
	 (9,'Ybycuí','',-26.0161928338459,-57.0219563148498,NULL,true,'16'),
	 (9,'Ybytymí','',-25.759197727229,-56.8022046627045,NULL,true,'17'),
	 (9,'General Bernardino Caballero','',-25.6919956069788,-56.8622623399506,NULL,true,'04'),
	 (9,'Caballero','',-25.693056,-56.857778,NULL,false,NULL),
	 (10,'Presidente Franco','',-25.5573819461387,-54.6035254777489,NULL,true,'02'),
	 (10,'Dr. Juan León Mallorquín','',-25.4381591584605,-55.2585486216736,NULL,true,'04'),
	 (10,'Hernandarias','',-25.409206376899,-54.6309329312134,NULL,true,'05'),
	 (10,'Itakyry','',-24.9838695811793,-55.154478447113,NULL,true,'06'),
	 (10,'Juan E. O''Leary','',-25.4225783164008,-55.3787841796875,NULL,true,'07');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (10,'Ñacunday','',-26.0148676211174,-54.6943613915405,NULL,true,'08'),
	 (10,'Yguazú','',-25.465497578408,-55.0036101428833,NULL,true,'09'),
	 (10,'Los Cedrales','',-25.6576000811396,-54.7226215054627,NULL,true,'10'),
	 (10,'Minga Guazú','',-25.4850765700795,-54.7640511064682,NULL,true,'11'),
	 (10,'Santa Rita','',-25.7953122058219,-55.0885107301636,NULL,true,'13'),
	 (10,'Naranjal','',-25.9728222256618,-55.1912355291138,NULL,true,'14'),
	 (10,'Santa Rosa del Monday','',-25.8130463250215,-54.9047538492126,NULL,true,'15'),
	 (10,'Minga Porá','',-24.8762021992322,-54.9330279827118,NULL,true,'16'),
	 (10,'Mbaracayú','',-25.0282168094839,-54.8241482155914,NULL,true,'17'),
	 (10,'San Alberto','',-24.9756133161979,-54.9159620714416,NULL,true,'18');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (10,'Iruña','',-26.1103216870203,-55.0569965767212,NULL,true,'19'),
	 (10,'Tavapy','',NULL,NULL,NULL,true,'21'),
	 (11,'Areguá','',-25.2975720675687,-57.4151732883607,NULL,true,'01'),
	 (10,'Raúl Peña','',NULL,NULL,NULL,false,NULL),
	 (11,'Capiatá','',-25.3549630615844,-57.440622330658,NULL,true,'02'),
	 (11,'Guarambaré','',-25.4920358947452,-57.4566504074097,NULL,true,'04'),
	 (11,'Itá','',-25.5120994426451,-57.3614646984253,NULL,true,'05'),
	 (11,'Itauguá','',-25.3956913995891,-57.3545627187461,NULL,true,'06'),
	 (11,'Itaguá','',-25.381797,-57.333097,NULL,false,NULL),
	 (11,'Laurelty','',-25.2923,-57.5107,NULL,false,NULL);
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (11,'Posta Ybycuá','',-25.26573,-57.48631,NULL,false,NULL),
	 (11,'Ypané - San Antonio','',-25.4287,-57.5476,NULL,false,NULL),
	 (11,'Central','',NULL,NULL,NULL,false,NULL),
	 (12,'Ñeembucú','',NULL,NULL,NULL,false,NULL),
	 (13,'Amambay','',NULL,NULL,NULL,false,NULL),
	 (14,'Carapa','',-23.968686,-55.268784,NULL,false,NULL),
	 (14,'Cristo Rey','',0.0,0.0,NULL,false,NULL),
	 (14,'Guyra Keha','',0.0,0.0,NULL,false,NULL),
	 (14,'Jasy Cañy','',-24.534,-55.892,NULL,false,NULL),
	 (14,'Santa Lucia','',0.0,0.0,NULL,false,NULL);
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (14,'Santa María','',0.0,0.0,NULL,false,NULL),
	 (14,'Ygatimi','',-24.121,-55.648,NULL,false,NULL),
	 (14,'Canindeyú','',NULL,NULL,NULL,false,NULL),
	 (15,'25 Leguas','',0.0,0.0,NULL,false,NULL),
	 (15,'Cerrito','Calle, Paraguay',-24.1948668,-56.561647,true,false,NULL),
	 (15,'Filadelfia','',-22.346821,-60.028954,NULL,false,NULL),
	 (15,'Fuerte Olimpo','',-21.035,-57.874,NULL,false,NULL),
	 (15,'Sajonia','',0.0,0.0,NULL,false,NULL),
	 (15,'Mariscal Estigarribia','',-22.019453,-60.612946,NULL,false,NULL),
	 (15,'Pedro P. Peña','',-22.471003,-62.292824,NULL,false,NULL);
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (15,'Presidente Hayes','',NULL,NULL,NULL,false,NULL),
	 (15,'Presidente Hayes','',NULL,NULL,NULL,false,NULL),
	 (16,'Fuerte Olimpo','',-21.035,-57.874,NULL,false,NULL),
	 (16,'La Victoria','',-22.29,-57.94,NULL,false,NULL),
	 (16,'Pozo Colorado','',-22.61718,-60.497589,NULL,false,NULL),
	 (16,'Villa Hayes','',-25.08486,-57.52047,NULL,false,NULL),
	 (16,'Boquerón','',NULL,NULL,NULL,false,NULL),
	 (17,'Alto Paraguay','',NULL,NULL,NULL,false,NULL),
	 (16,'Dr. Pedro P. Peña','',-22.471003,-62.292824,NULL,false,NULL),
	 (16,'Fernheim','',-22.35395,-60.03539,NULL,false,NULL);
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (16,'Mariscal Estigarribia','',-22.0304,-60.604,NULL,false,NULL),
	 (16,'Pedro P. Peña','',-22.471003,-62.292824,NULL,false,NULL),
	 (20,'La Encarnación','',-25.2845273089531,-57.6388777840614,NULL,false,NULL),
	 (20,'Asunción','',-25.304696418121,-57.5599710311889,NULL,true,'00'),
	 (11,'Limpio','',-25.1732434443437,-57.4827003173828,NULL,true,'08'),
	 (11,'Luque','',-25.267300223957,-57.4926219100952,NULL,true,'09'),
	 (11,'Mariano Roque Alonso','',-25.2123341773313,-57.5329093565702,NULL,true,'10'),
	 (11,'Nueva Italia','',-25.6117203567275,-57.4693951503277,NULL,true,'11'),
	 (11,'Ñemby','',-25.3939690942592,-57.5446589855194,NULL,true,'12'),
	 (11,'San Antonio','',-25.4278860851419,-57.5458619285583,NULL,true,'13');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (11,'Villa Elisa','',-25.3758290546104,-57.5816653043985,NULL,true,'15'),
	 (11,'Villeta','',-25.5090383895871,-57.5596137619019,NULL,true,'16'),
	 (11,'Ypacaraí','',-25.4014358208798,-57.2892169219256,NULL,true,'17'),
	 (11,'Ypané','',-25.4511434647159,-57.5299038478851,NULL,true,'18'),
	 (11,'Julián Augusto Saldívar','',-25.4487000106774,-57.404014669342,NULL,true,'19'),
	 (12,'Pilar','',-26.8670338512742,-58.2962509619713,NULL,true,'01'),
	 (12,'Cerrito','',-27.3327204391752,-57.6407582387924,NULL,true,'03'),
	 (12,'Desmochados','',-27.1204013344568,-58.091741806221,NULL,true,'04'),
	 (12,'General José Eduvigis Díaz','',-27.2019687353244,-58.3698583068848,NULL,true,'05'),
	 (12,'Guazú Cuá','',-26.8808947147437,-57.967965101242,NULL,true,'06');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (12,'Humaitá','',-27.0664071002048,-58.505432537365,NULL,true,'07'),
	 (12,'Isla Umbú','',-26.9820625608909,-58.2717731779098,NULL,true,'08'),
	 (12,'Mayor Martínez','',-27.1448060061149,-58.2316663188935,NULL,true,'10'),
	 (12,'Paso de Patria','',-27.2426689990745,-58.5549986588955,NULL,true,'11'),
	 (12,'San Juan Bautista','',-26.6959104500905,-57.8030536441804,NULL,true,'12'),
	 (12,'Tacuaras','',-26.814821379126,-58.09995149823,NULL,true,'13'),
	 (12,'Villa Franca','',-26.3147618510346,-58.1462303472214,NULL,true,'14'),
	 (12,'Villa Oliva','',-26.0169122752533,-57.8569869390564,NULL,true,'15'),
	 (13,'Pedro Juan Caballero','',-22.532564413825,-55.7471758601189,NULL,true,'01'),
	 (13,'Bella Vista','',-22.1167294652995,-56.5165042552948,NULL,true,'02');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (13,'Capitán Bado','',-23.2600206632958,-55.540005364418,NULL,true,'03'),
	 (14,'Corpus Christi','',-24.0774208941445,-54.9421758976746,NULL,true,'02'),
	 (13,'Zanja Pyta','',NULL,NULL,NULL,true,'04'),
	 (13,'Karapai','',NULL,NULL,NULL,true,'05'),
	 (14,'Curuguaty','',-24.477465373231,-55.7017535241508,NULL,true,'03'),
	 (14,'Villa Ygatimí','',-24.1254161346828,-55.6406507472992,NULL,true,'04'),
	 (14,'Itanará','',-23.8186805193201,-55.7822015264588,NULL,true,'05'),
	 (14,'Francisco Caballero Alvarez','',-24.1525903020664,-54.6696777725219,NULL,true,'07'),
	 (14,'Katueté','',-24.2472971931699,-54.7577478306884,NULL,true,'08'),
	 (14,'Nueva Esperanza','',-24.5082466415123,-54.8579980846557,NULL,true,'10');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (14,'Yasy Cañy','',-24.5306424520157,-55.8679674072265,NULL,true,'11'),
	 (14,'Ybyrarovaná','',NULL,NULL,NULL,true,'12'),
	 (14,'Yby Pyta','',NULL,NULL,NULL,true,'13'),
	 (15,'Pozo Colorado','',-23.4960845854075,-58.7930927116394,NULL,true,'01'),
	 (15,'Benjamín Aceval','',-24.9894371597264,-57.5557479517594,NULL,true,'02'),
	 (15,'Puerto Pinasco','',-22.6460810818729,-57.8408485717583,NULL,true,'03'),
	 (15,'Nanawa','',-25.2953618660717,-57.6835777275086,NULL,true,'05'),
	 (15,'José Falcón','',-25.253167388113,-57.7140662969589,NULL,true,'06'),
	 (15,'Teniente Irala Fernández','',-22.6643018272953,-59.7588761865082,true,true,'07'),
	 (15,'General Bruguez','',-24.7551326075324,-58.818269111084,true,true,'09');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (15,'Menno','',-22.3833,-59.8333,NULL,false,'56'),
	 (16,'Pedro P. Peña','',-22.471003,-62.292824,NULL,true,'01'),
	 (16,'Mariscal Estigarribia','',-22.0299757294074,-60.6141261719665,NULL,true,'02'),
	 (16,'Filadelfia','',-22.3480713041391,-60.0291042037048,NULL,true,'04'),
	 (16,'Loma Plata','',-22.3791465070114,-59.8312421481323,NULL,true,'05'),
	 (16,'Menno','',-22.3833,-59.8333,NULL,true,'56'),
	 (16,'Fernheim','',-22.35395,-60.03539,NULL,true,'57'),
	 (16,'Neuland','',-22.647918,-60.129719,NULL,true,'58'),
	 (17,'Fuerte Olimpo','',-21.0359239462287,-57.8751639044381,NULL,true,'01'),
	 (17,'Puerto Casado','',-22.2897,-57.9399,NULL,true,'02');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (17,'Bahía Negra','',-20.2303588062469,-58.1680669090538,NULL,true,'04'),
	 (17,'Carmelo Peralta','',-21.6717065832251,-57.918376888916,true,true,'05'),
	 (17,'La Victoria','',-22.2899679825792,-57.9400088515205,NULL,true,NULL),
	 (20,'Capital','',NULL,NULL,NULL,false,NULL),
	 (100,'Territorio Extranjero','',NULL,NULL,NULL,true,NULL),
	 (20,'San Roque','',-25.2889282334743,-57.620753743434,NULL,false,NULL),
	 (20,'Bañado Sur','',NULL,NULL,NULL,false,NULL),
	 (20,'La Catedral','',-25.2814448230556,-57.6326244907379,NULL,false,NULL),
	 (20,'La Recoleta','',-25.2901647914534,-57.589731661377,NULL,false,NULL),
	 (20,'Santísima Trinidad','',-25.2591476630262,-57.580630511856,NULL,false,NULL);
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (1,'Concepción','',-23.4085891658805,-57.4257242645264,NULL,true,'01'),
	 (1,'Horqueta','',-23.3468381601019,-57.0467465820312,NULL,true,'03'),
	 (1,'Paso Barreto','',NULL,NULL,NULL,true,'11'),
	 (15,'Tte. Esteban Martínez','',-24.0832978055411,-59.805278788269,true,true,'08'),
	 (2,'Tacuati','',-23.4585441061677,-56.7403239021301,NULL,true,'10'),
	 (2,'Capiibary','',-24.796084383573,-56.0354890899658,NULL,true,'17'),
	 (3,'Caacupé','Dr. Venancio Pino, Caacupe, Paraguay',-25.3796636114131,-57.1433851858792,true,true,'01'),
	 (3,'Mbocayaty del Yhaguy','',-25.3427621048102,-56.7270637301635,NULL,true,'12'),
	 (3,'San José Obrero','',-25.1766311258595,-56.9128038028717,NULL,true,'20'),
	 (4,'General Eugenio A. Garay','',-25.9392382593721,-56.107700592041,NULL,true,'06');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (16,'Teniente Irala Fernandez','',-21.7799053425296,-60.46875,NULL,false,NULL),
	 (4,'Dr. Bottrell','',-25.6154952795044,-56.3400365105896,NULL,true,'16'),
	 (5,'Dr. Cecilio Báez','',-25.0709926050506,-56.2436435230255,NULL,true,'04'),
	 (5,'Dr. Juan Eulogio Estigarribia','',-25.4298872040413,-55.2455576732635,NULL,true,'12'),
	 (5,'Tembiaporá','',-25.340894816342,-55.4288410874786,NULL,true,'21'),
	 (6,'Buena Vista','',-26.1834529516782,-56.0829068809509,NULL,true,'03'),
	 (6,'General Higinio Morínigo','',-26.0267170140907,-56.083235219574,NULL,true,'05'),
	 (7,'Capitán Meza','',-26.9376230990795,-55.2341505449829,NULL,true,'04'),
	 (7,'General Artigas','',-26.9397155670955,-56.2199574920654,NULL,true,'12'),
	 (7,'Mayor Julio Dionisio Otaño','',-26.3503190966963,-54.7247390674591,NULL,true,'18');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (7,'Yatytay','',-26.6746368714825,-55.0860081031799,NULL,true,'27'),
	 (8,'San Miguel','',-26.5311590491618,-57.0396420634765,NULL,true,'04'),
	 (9,'Paraguarí','',-25.6238491132136,-57.1499767742157,NULL,true,'01'),
	 (9,'Mbuyapey','',-26.2225052112744,-56.758171661377,NULL,true,'08'),
	 (9,'Yaguarón','',-25.5620347698243,-57.2842702579499,NULL,true,'15'),
	 (10,'Domingo Martínez de Irala','',-25.9377273279264,-54.723844555542,NULL,true,'03'),
	 (10,'San Cristóbal','',-25.8909243896585,-55.4674171190491,NULL,true,'12'),
	 (10,'Santa Fe del Paraná','',-25.2214520578084,-54.7052908333435,NULL,true,'20'),
	 (11,'Fernando de la Mora','',-25.3232355723383,-57.5550981165161,NULL,true,'03'),
	 (11,'Lambaré','',-25.342112392292,-57.6255729055405,NULL,true,'07');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (11,'San Lorenzo','',-25.3500551320056,-57.509627116394,NULL,true,'14'),
	 (12,'Alberdi','',-26.1911467381065,-58.1299804662705,NULL,true,'02'),
	 (12,'Laureles','',-27.2473850828378,-57.4593287460327,NULL,true,'09'),
	 (12,'Villalbín','',-27.1398411168262,-57.9329685767212,NULL,true,'16'),
	 (14,'Salto del Guairá','',-24.0585193373376,-54.3071688954925,NULL,true,'01'),
	 (14,'La Paloma del Espíritu Santo','',-24.1295859575849,-54.6118064269142,NULL,true,'09'),
	 (15,'Villa Hayes','',-25.0910258912724,-57.5347069259644,NULL,true,'04'),
	 (16,'General Eugenio A. Garay','',-20.50228,-62.132492,NULL,true,'03'),
	 (17,'Mayor Pablo Lagerenza','',NULL,NULL,NULL,true,'03'),
	 (2,'San Vicente Pancholo',NULL,NULL,NULL,NULL,true,'21');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (1,'Arroyito',NULL,NULL,NULL,NULL,true,'12'),
	 (9,'Maria Antonia',NULL,NULL,NULL,NULL,true,'18'),
	 (99,'Territorio Paraguayo','',NULL,NULL,NULL,true,'99'),
	 (5,'Guayaibi','',-24.522,-56.4076,NULL,false,NULL),
	 (2,'Guayaibi','',-24.5218340609147,-56.407787754631,NULL,true,'16'),
	 (9,'San Roque González de Santacruz','',-25.8814618043826,-57.2906109550476,NULL,true,'12'),
	 (2,'San Pedro del Ycuamandyjú','',-24.0904114948218,-57.0759708465577,NULL,true,'01'),
	 (10,'Dr. Raúl Peña','',NULL,NULL,NULL,true,'22'),
	 (14,'Maracana',NULL,NULL,NULL,NULL,true,'14'),
	 (20,'Santa María','',-25.3147914330917,-57.6483659114837,NULL,false,NULL);
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (14,'Ypejhú','',-23.8875543793618,-55.4398886375427,NULL,true,'06'),
	 (16,'Boquerón',NULL,NULL,NULL,NULL,true,'06'),
	 (15,'Campo Aceval',NULL,NULL,NULL,NULL,true,'10'),
	 (14,'Laurel',NULL,NULL,NULL,NULL,true,'16'),
	 (14,'Puerto Adela',NULL,NULL,NULL,NULL,true,'15'),
	 (13,'Cerro Corá',NULL,NULL,NULL,NULL,true,'06'),
	 (2,'San José del Rosario',NULL,NULL,NULL,NULL,true,'22'),
	 (1,'Paso Horqueta',NULL,NULL,NULL,NULL,true,'13'),
	 (1,'Itacuá',NULL,NULL,NULL,NULL,true,'14'),
	 (15,'Nueva Asunción',NULL,NULL,NULL,NULL,true,'11');
INSERT INTO distrito (departamento_id,descripcion,address,latitude,longitude,gmaps,estado,codigo_distrito) VALUES
	 (2,'San Pedro',NULL,NULL,NULL,NULL,true,'01');
