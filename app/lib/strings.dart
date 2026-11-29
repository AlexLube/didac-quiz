/// Textos de la interfaz en español e inglés.
class Strings {
  static String lang = 'es';

  static const Map<String, Map<String, String>> _t = {
    'app_name': {'es': 'DidacCine Quiz', 'en': 'DidacCine Quiz'},
    'tagline': {'es': 'El reto diario de cine', 'en': 'The daily movie challenge'},
    'tab_today': {'es': 'Hoy', 'en': 'Today'},
    'tab_rankings': {'es': 'Rankings', 'en': 'Rankings'},
    'tab_profile': {'es': 'Perfil', 'en': 'Profile'},
    'billboard': {'es': 'Más cartelera', 'en': 'More on the bill'},
    'tile_mystery': {'es': 'Película misteriosa', 'en': 'Mystery film'},
    'tile_mystery_sub': {'es': 'Adivina con pistas', 'en': 'Guess from clues'},
    'tile_duels': {'es': 'Duelos', 'en': 'Duels'},
    'tile_duels_sub': {'es': 'Uno contra uno', 'en': 'One on one'},
    'tile_collection': {'es': 'Colección', 'en': 'Collection'},
    'tile_collection_sub': {'es': '{n} de {t} personajes', 'en': '{n} of {t} characters'},
    'tile_solutions': {'es': 'Soluciones de ayer', 'en': "Yesterday's answers"},
    'tile_solutions_sub': {'es': 'Repasa y aprende', 'en': 'Review and learn'},
    'loading': {'es': 'Cargando…', 'en': 'Loading…'},
    'retry': {'es': 'Reintentar', 'en': 'Retry'},
    'error_generic': {'es': 'Algo ha fallado. Revisa tu conexión.', 'en': 'Something went wrong. Check your connection.'},
    'not_configured': {
      'es': 'Esta compilación no tiene configurado el servidor (SUPABASE_URL y SUPABASE_ANON_KEY).',
      'en': 'This build has no server configured (SUPABASE_URL and SUPABASE_ANON_KEY).'
    },
    'streak_freeze_hint': {
      'es': 'Comodín de racha: cubre un día sin jugar. Ganas uno cada 7 días seguidos.',
      'en': 'Streak freeze: covers one missed day. You earn one every 7 days in a row.'
    },
    'reminder_setting': {'es': 'Aviso diario', 'en': 'Daily reminder'},
    'reminder_off': {'es': 'Desactivado', 'en': 'Off'},
    'reminder_at': {'es': 'Cada día a las {t}', 'en': 'Every day at {t}'},
    'reminder_denied': {'es': 'Sin permiso de notificaciones: actívalo en los ajustes del móvil.', 'en': 'No notification permission: enable it in your phone settings.'},
    'mystery_title': {'es': 'Película misteriosa', 'en': 'Mystery film'},
    'mystery_card': {'es': 'Película misteriosa: adivina la peli con pistas', 'en': 'Mystery film: guess it from the clues'},
    'mystery_intro': {'es': 'Cada fallo abre una pista más. ¿Cuántas necesitas?', 'en': 'Every miss opens another clue. How many do you need?'},
    'mystery_won': {'es': '¡Bien visto! La has adivinado en {n} intento(s).', 'en': 'Nicely done! Solved in {n} attempt(s).'},
    'mystery_lost': {'es': 'Esta vez se te ha escapado. ¡Mañana hay otra!', 'en': 'It got away this time. A new one tomorrow!'},
    'mystery_locked': {'es': 'Pista bloqueada', 'en': 'Locked clue'},
    'mystery_hint': {'es': 'Escribe el título de la película', 'en': 'Type the film title'},
    'mystery_guess': {'es': 'Adivinar', 'en': 'Guess'},
    'mystery_none': {'es': 'Hoy no hay película misteriosa. Vuelve mañana.', 'en': 'No mystery film today. Come back tomorrow.'},
    'mystery_share': {'es': 'DidacCine Quiz · Película misteriosa {r}\n{row}', 'en': 'DidacCine Quiz · Mystery film {r}\n{row}'},
    'err_invalid_guess': {'es': 'Escribe un título.', 'en': 'Type a title.'},
    'duels_title': {'es': 'Duelos', 'en': 'Duels'},
    'duels_card': {'es': 'Duelos: reta a un amigo al reto de hoy', 'en': "Duels: challenge a friend to today's quiz"},
    'duel_alias_hint': {'es': 'Alias del jugador al que retas', 'en': 'Alias of the player you challenge'},
    'duel_send': {'es': 'Retar', 'en': 'Challenge'},
    'duel_sent': {'es': '¡Reto enviado! Cuando los dos terminéis, veréis quién gana.', 'en': 'Challenge sent! When you both finish, you will see who wins.'},
    'duel_empty': {'es': 'Aún no tienes duelos. ¡Reta a alguien!', 'en': 'No duels yet. Challenge someone!'},
    'duel_vs': {'es': 'contra {r}', 'en': 'vs {r}'},
    'duel_incoming': {'es': '{r} te ha retado', 'en': '{r} challenged you'},
    'duel_won': {'es': 'Ganaste {a}–{b}', 'en': 'You won {a}–{b}'},
    'duel_lost': {'es': 'Perdiste {a}–{b}', 'en': 'You lost {a}–{b}'},
    'duel_tie': {'es': 'Empate {a}–{b}', 'en': 'Tie {a}–{b}'},
    'duel_wait_rival': {'es': 'Esperando al rival', 'en': 'Waiting for your rival'},
    'duel_play_now': {'es': 'Juega el reto de hoy para decidirlo', 'en': "Play today's quiz to settle it"},
    'duel_expired': {'es': 'Caducado', 'en': 'Expired'},
    'duel_decline': {'es': 'Rechazar', 'en': 'Decline'},
    'err_player_not_found': {'es': 'No existe ningún jugador con ese alias.', 'en': 'No player with that alias.'},
    'err_duel_self': {'es': 'No puedes retarte a ti mismo.', 'en': "You can't challenge yourself."},
    'err_too_many_duels': {'es': 'Hoy ya has lanzado 5 duelos.', 'en': "You've sent 5 duels today."},
    'character_new': {'es': '¡Nuevo personaje!', 'en': 'New character!'},
    'poster_footer': {'es': 'EL QUIZ DIARIO DE CINE · GRATIS', 'en': 'THE DAILY CINEMA QUIZ · FREE'},
    'duel_intro': {'es': 'Reta a un amigo: mismas preguntas, gana quien más puntos saque.', 'en': 'Challenge a friend: same questions, most points wins.'},
    'class_view': {'es': 'Vista de profesor', 'en': 'Teacher view'},
    'class_summary': {'es': '{p} de {t} han jugado hoy', 'en': '{p} of {t} played today'},
    'class_accuracy': {'es': 'Acierto medio de la semana: {a} %', 'en': 'Average accuracy this week: {a} %'},
    'class_days': {'es': '{d}/7 días', 'en': '{d}/7 days'},
    'class_not_played': {'es': 'Aún no ha jugado hoy', 'en': "Hasn't played today yet"},
    'class_played': {'es': 'Ha jugado hoy', 'en': 'Played today'},
    'class_never': {'es': 'Nunca ha jugado', 'en': 'Never played'},
    'class_last': {'es': 'Última partida: {d}', 'en': 'Last game: {d}'},
    'class_hint': {'es': 'Los alumnos que no han jugado hoy aparecen primero.', 'en': "Students who haven't played today come first."},
    'avatar_use': {'es': 'Usar como avatar', 'en': 'Use as avatar'},
    'avatar_remove': {'es': 'Quitar avatar', 'en': 'Remove avatar'},
    'collection_title': {'es': 'Colección de personajes', 'en': 'Character collection'},
    'collection_card': {'es': 'Tu colección de personajes', 'en': 'Your character collection'},
    'collection_count': {'es': '{n} de {m} personajes', 'en': '{n} of {m} characters'},
    'collection_next': {'es': 'Próximo personaje en {n} partida(s)', 'en': 'Next character in {n} game(s)'},
    'collection_done': {'es': '¡Colección completa!', 'en': 'Collection complete!'},
    'collection_locked': {'es': 'Se desbloquea al jugar {n} partidas', 'en': 'Unlocks after {n} games'},
    'sfx_setting': {'es': 'Efectos de sonido', 'en': 'Sound effects'},
    'reminder_title': {'es': '¡Hay reto nuevo!', 'en': 'New challenge!'},
    'reminder_body': {'es': 'La claqueta te espera: 10 preguntas de cine y tu racha.', 'en': 'The clapperboard is waiting: 10 movie questions and your streak.'},
    // Mascota y niveles
    'mascot_hello': {'es': '¡Hola! ¿Listo para el reto de hoy?', 'en': 'Hi! Ready for today\'s challenge?'},
    'mascot_continue': {'es': 'Te queda la partida a medias. ¡A por ella!', 'en': 'Your game is half done. Let\'s finish it!'},
    'mascot_streak': {'es': '¡{n} días seguidos! No rompas la racha.', 'en': '{n} days in a row! Keep the streak alive.'},
    'mascot_great': {'es': '¡Gran sesión! Eres un crack del cine.', 'en': 'Great session! You\'re a movie buff.'},
    'mascot_good': {'es': 'Buen reto. Mañana, más.', 'en': 'Nice run. More tomorrow.'},
    'mascot_tomorrow': {'es': 'Mañana hay otro estreno. ¡Revancha!', 'en': 'Another premiere tomorrow. Rematch!'},
    'mascot_no_challenge': {'es': 'Hoy no hay función. Vuelve mañana.', 'en': 'No show today. Come back tomorrow.'},
    'level_spectator': {'es': 'Espectador', 'en': 'Spectator'},
    'level_ticket': {'es': 'Taquillero', 'en': 'Box office'},
    'level_projectionist': {'es': 'Proyeccionista', 'en': 'Projectionist'},
    'level_editor': {'es': 'Montador', 'en': 'Editor'},
    'level_director': {'es': 'Director', 'en': 'Director'},
    'level_producer': {'es': 'Productor', 'en': 'Producer'},
    'level_next': {'es': '{n} puntos para subir', 'en': '{n} points to level up'},
    'level_max': {'es': 'Nivel máximo', 'en': 'Max level'},
    // Hoy
    'today_challenge': {'es': 'Reto de hoy', 'en': "Today's challenge"},
    'no_challenge': {'es': 'Hoy no hay reto disponible. ¡Vuelve mañana!', 'en': 'No challenge today. Come back tomorrow!'},
    'play': {'es': 'Jugar', 'en': 'Play'},
    'continue': {'es': 'Continuar', 'en': 'Continue'},
    'see_result': {'es': 'Ver mi resultado', 'en': 'See my result'},
    'questions_points': {'es': '10 preguntas · hasta {max} puntos', 'en': '10 questions · up to {max} points'},
    'rules_short': {
      'es': 'Cada pregunta da de 0 a 3 puntos, a veces parciales. 20 segundos por pregunta. Una partida al día.',
      'en': 'Each question gives 0 to 3 points, sometimes partial. 20 seconds per question. One game a day.'
    },
    'streak': {'es': 'Racha', 'en': 'Streak'},
    'days': {'es': 'días', 'en': 'days'},
    'jokers_left': {'es': 'Comodines 50/50 esta semana', 'en': '50/50 jokers this week'},
    'yesterday_solutions': {'es': 'Soluciones de ayer', 'en': "Yesterday's answers"},
    'guide_button': {'es': 'Llévala a clase: guía didáctica gratis', 'en': 'Take it to class: free teaching guide'},
    'new_challenge_in': {'es': 'Nuevo reto en {t}', 'en': 'New challenge in {t}'},
    'guest_banner': {
      'es': 'Estás jugando como invitado. Crea una cuenta para entrar en los rankings.',
      'en': "You're playing as a guest. Create an account to join the rankings."
    },
    // Formatos nuevos
    'photo': {'es': 'Foto', 'en': 'Photo'},
    'points_word': {'es': 'PUNTOS', 'en': 'POINTS'},
    'badge_streak_3': {'es': 'Racha de 3', 'en': '3-day streak'},
    'badge_streak_7': {'es': 'Semana de cine', 'en': 'Movie week'},
    'badge_streak_30': {'es': 'Mes de estreno', 'en': 'Month of premieres'},
    'badge_streak_100': {'es': 'Leyenda', 'en': 'Legend'},
    'badges': {'es': 'Insignias', 'en': 'Badges'},
    'special_day': {'es': 'RETO ESPECIAL', 'en': 'SPECIAL CHALLENGE'},
    'spotlight_day': {'es': 'HOY, ESPECIAL', 'en': 'TODAY: FEATURED'},
    'share_image_failed': {'es': 'No se pudo crear la imagen; se comparte el texto.', 'en': 'Could not create the image; sharing the text.'},
    'confirm': {'es': 'Confirmar', 'en': 'Confirm'},
    'slider_hint': {'es': 'Desliza para elegir el año', 'en': 'Slide to pick the year'},
    'map_hint': {'es': 'Toca el mapa para colocar el marcador. Pellizca para ampliar.', 'en': 'Tap the map to drop the pin. Pinch to zoom.'},
    'match_drop': {'es': 'Suelta aquí', 'en': 'Drop here'},
    'match_hint': {'es': 'Arrastra cada opción a su pareja (o tócala y toca el hueco).', 'en': 'Drag each item to its pair (or tap it, then tap the slot).'},
    'true_short': {'es': 'V', 'en': 'T'},
    'false_short': {'es': 'F', 'en': 'F'},
    'type_title': {'es': 'Escribe el título…', 'en': 'Type the title…'},
    'worth_now': {'es': 'Ahora vale {n} pts', 'en': 'Worth {n} pts now'},
    'almost': {'es': '¡Casi!', 'en': 'Almost!'},
    'pick_two_hint': {'es': 'Elige exactamente dos', 'en': 'Pick exactly two'},
    // Juego
    'question_n': {'es': 'Pregunta {n} de 10', 'en': 'Question {n} of 10'},
    'easy': {'es': 'Fácil', 'en': 'Easy'},
    'medium': {'es': 'Media', 'en': 'Medium'},
    'hard': {'es': 'Difícil', 'en': 'Hard'},
    'pts': {'es': 'pts', 'en': 'pts'},
    'pt': {'es': 'pt', 'en': 'pt'},
    'joker_ad': {'es': '50/50 con anuncio', 'en': '50/50 with an ad'},
    'joker': {'es': '50/50', 'en': '50/50'},
    'listen': {'es': 'Escucha con atención…', 'en': 'Listen carefully…'},
    'audio_error': {'es': 'No se pudo cargar el audio', 'en': 'Audio could not be loaded'},
    'confirm_order': {'es': 'Confirmar orden', 'en': 'Confirm order'},
    'drag_to_order': {'es': 'Arrastra para ordenar (arriba, la más antigua)', 'en': 'Drag to reorder (oldest on top)'},
    'correct': {'es': '¡Correcto!', 'en': 'Correct!'},
    'wrong': {'es': 'Fallo', 'en': 'Wrong'},
    'timeout': {'es': '¡Se acabó el tiempo!', 'en': "Time's up!"},
    'leave_game_title': {'es': '¿Salir del reto?', 'en': 'Leave the challenge?'},
    'leave_game_body': {
      'es': 'El tiempo sigue corriendo en el servidor. Si no vuelves a tiempo, la pregunta contará como fallo.',
      'en': 'The clock keeps running on the server. If you do not come back in time, the question counts as wrong.'
    },
    'leave': {'es': 'Salir', 'en': 'Leave'},
    'stay': {'es': 'Seguir jugando', 'en': 'Keep playing'},
    'report': {'es': 'Reportar pregunta', 'en': 'Report question'},
    'report_hint': {'es': '¿Qué le pasa a esta pregunta?', 'en': "What's wrong with this question?"},
    'report_sent': {'es': 'Gracias, lo revisaremos.', 'en': "Thanks, we'll review it."},
    'send': {'es': 'Enviar', 'en': 'Send'},
    'cancel': {'es': 'Cancelar', 'en': 'Cancel'},
    // Resultado
    'your_result': {'es': 'Tu resultado', 'en': 'Your result'},
    'points_of': {'es': '{p} de {max} puntos', 'en': '{p} of {max} points'},
    'total_time': {'es': 'Tiempo total', 'en': 'Total time'},
    'share': {'es': 'Compartir', 'en': 'Share'},
    'see_rankings': {'es': 'Ver rankings', 'en': 'See rankings'},
    'solutions_tomorrow': {
      'es': 'Las soluciones se publican mañana, cuando el reto se cierre para todo el mundo.',
      'en': 'Answers are published tomorrow, once the challenge closes worldwide.'
    },
    'streak_lost': {'es': 'Has perdido una racha de {n} días.', 'en': 'You lost a {n}-day streak.'},
    'restore_streak': {'es': 'Recuperarla viendo un anuncio', 'en': 'Restore it by watching an ad'},
    'streak_restored': {'es': '¡Racha recuperada!', 'en': 'Streak restored!'},
    'ad_not_available': {'es': 'No hay anuncio disponible ahora. Inténtalo más tarde.', 'en': 'No ad available right now. Try again later.'},
    'create_account_to_rank': {'es': 'Crea tu cuenta para guardar esta puntuación', 'en': 'Create your account to keep this score'},
    // Rankings
    'world': {'es': 'Mundial', 'en': 'World'},
    'country': {'es': 'País', 'en': 'Country'},
    'local': {'es': 'Local', 'en': 'Local'},
    'day': {'es': 'Hoy', 'en': 'Today'},
    'week': {'es': 'Semana', 'en': 'Week'},
    'month': {'es': 'Mes', 'en': 'Month'},
    'all_time': {'es': 'Histórico', 'en': 'All time'},
    'players': {'es': 'jugadores', 'en': 'players'},
    'you': {'es': 'Tú', 'en': 'You'},
    'area_of': {'es': 'Área de {name}', 'en': '{name} area'},
    'no_players_yet': {'es': 'Todavía no hay nadie aquí. ¡Sé el primero!', 'en': 'Nobody here yet. Be the first!'},
    'rankings_need_account': {'es': 'Crea una cuenta para ver tu país y tu ciudad.', 'en': 'Create an account to see your country and city.'},
    // Ligas privadas
    'leagues': {'es': 'Ligas', 'en': 'Leagues'},
    'my_leagues': {'es': 'Mis ligas', 'en': 'My leagues'},
    'leagues_intro': {
      'es': 'Crea una liga y compite con tus amigos con las mismas partidas del reto diario.',
      'en': 'Create a league and compete with your friends using the same daily games.'
    },
    'create_league': {'es': 'Crear liga', 'en': 'Create league'},
    'join_league': {'es': 'Unirme con código', 'en': 'Join with code'},
    'league_name': {'es': 'Nombre de la liga', 'en': 'League name'},
    'invite_code': {'es': 'Código de invitación', 'en': 'Invite code'},
    'invite_friends': {'es': 'Invitar amigos', 'en': 'Invite friends'},
    'invite_text': {
      'es': '¡Únete a mi liga «{name}» en DidacCine Quiz! Código: {code}',
      'en': 'Join my league “{name}” on DidacCine Quiz! Code: {code}'
    },
    'members_n': {'es': '{n} miembros', 'en': '{n} members'},
    'owner': {'es': 'Creador', 'en': 'Owner'},
    'leave_league': {'es': 'Salir de la liga', 'en': 'Leave league'},
    'delete_league': {'es': 'Borrar la liga', 'en': 'Delete league'},
    'delete_league_confirm': {'es': 'Se borrará la liga para todos sus miembros.', 'en': 'The league will be deleted for all members.'},
    'remove_member': {'es': 'Expulsar a {alias}', 'en': 'Remove {alias}'},
    'no_leagues': {'es': 'Todavía no estás en ninguna liga.', 'en': "You're not in any league yet."},
    'leagues_need_account': {'es': 'Crea una cuenta para jugar ligas con tus amigos.', 'en': 'Create an account to play leagues with your friends.'},
    'joined_league': {'es': 'Te has unido a «{name}»', 'en': 'You joined “{name}”'},
    'err_invalid_league_name': {'es': 'El nombre debe tener entre 3 y 40 caracteres y no puede ser ofensivo.', 'en': 'The name must be 3-40 characters and not offensive.'},
    'err_league_not_found': {'es': 'No existe ninguna liga con ese código.', 'en': 'No league with that code.'},
    'err_league_full': {'es': 'Esa liga está llena (máximo 100).', 'en': 'That league is full (max 100).'},
    'err_too_many_leagues': {'es': 'Puedes estar como máximo en 20 ligas.', 'en': 'You can be in at most 20 leagues.'},
    // Perfil y cuentas
    'create_account': {'es': 'Crear cuenta', 'en': 'Create account'},
    'login': {'es': 'Iniciar sesión', 'en': 'Log in'},
    'logout': {'es': 'Cerrar sesión', 'en': 'Log out'},
    'alias': {'es': 'Alias', 'en': 'Username'},
    'alias_help': {'es': '3-20 caracteres: letras, números, _ . -', 'en': '3-20 characters: letters, numbers, _ . -'},
    'password': {'es': 'Contraseña', 'en': 'Password'},
    'password_help': {'es': 'Mínimo 8 caracteres', 'en': 'At least 8 characters'},
    'birth_year': {'es': 'Año de nacimiento', 'en': 'Year of birth'},
    'city': {'es': 'Ciudad', 'en': 'City'},
    'search_city': {'es': 'Busca tu ciudad', 'en': 'Search your city'},
    'choose_country': {'es': 'Elige tu país', 'en': 'Choose your country'},
    'continue_google': {'es': 'Continuar con Google', 'en': 'Continue with Google'},
    'continue_apple': {'es': 'Continuar con Apple', 'en': 'Continue with Apple'},
    'or': {'es': 'o', 'en': 'or'},
    'or_alias': {'es': 'o con alias y contraseña', 'en': 'or with username and password'},
    'email': {'es': 'Tu correo', 'en': 'Your email'},
    'email_send_link': {'es': 'Enviarme un enlace para entrar', 'en': 'Email me a sign-in link'},
    'email_link_note': {
      'es': 'Sin contraseña. Es la misma cuenta de DidacCine en la web y en la app Aula.',
      'en': 'No password. The same DidacCine account works on the website and the Aula app.'
    },
    'email_sent': {
      'es': 'Te hemos enviado un enlace a {email}. Ábrelo en este dispositivo para entrar.',
      'en': 'We sent a link to {email}. Open it on this device to sign in.'
    },
    'err_email_invalid': {'es': 'Escribe un correo válido.', 'en': 'Enter a valid email.'},
    'err_email_send': {
      'es': 'No hemos podido enviar el enlace. Inténtalo de nuevo en unos minutos.',
      'en': 'We could not send the link. Try again in a few minutes.'
    },
    'no_email_note': {
      'es': 'Sin email ni teléfono. Solo un alias y una contraseña.',
      'en': 'No email or phone. Just a username and a password.'
    },
    'forgot_password': {'es': '¿Has olvidado la contraseña?', 'en': 'Forgot your password?'},
    'recover_account': {'es': 'Recuperar cuenta', 'en': 'Recover account'},
    'recovery_code': {'es': 'Código de recuperación', 'en': 'Recovery code'},
    'new_password': {'es': 'Nueva contraseña', 'en': 'New password'},
    'recovery_code_title': {'es': 'Guarda tu código de recuperación', 'en': 'Save your recovery code'},
    'recovery_code_body': {
      'es': 'Es la única forma de recuperar tu cuenta si olvidas la contraseña. Solo se muestra ahora: cópialo o haz una captura.',
      'en': 'It is the only way to recover your account if you forget your password. It is shown only now: copy it or take a screenshot.'
    },
    'copy': {'es': 'Copiar', 'en': 'Copy'},
    'copied': {'es': 'Copiado', 'en': 'Copied'},
    'saved_it': {'es': 'Ya lo he guardado', 'en': "I've saved it"},
    'new_recovery_code': {'es': 'Generar nuevo código de recuperación', 'en': 'Generate a new recovery code'},
    'complete_profile': {'es': 'Completa tu perfil', 'en': 'Complete your profile'},
    'best_streak': {'es': 'Mejor racha', 'en': 'Best streak'},
    'change_location': {'es': 'Cambiar país o ciudad', 'en': 'Change country or city'},
    'location_available_on': {'es': 'Podrás cambiarla a partir del {d}', 'en': 'You can change it from {d}'},
    'language': {'es': 'Idioma', 'en': 'Language'},
    'privacy': {'es': 'Política de privacidad', 'en': 'Privacy policy'},
    'legal_notice': {
      'es': 'DidacCine Quiz no está afiliado ni patrocinado por ninguna academia, estudio o festival de cine. Datos de películas: Wikidata (CC0). Lugares: GeoNames (CC BY 4.0).',
      'en': 'DidacCine Quiz is not affiliated with or sponsored by any film academy, studio or festival. Film data: Wikidata (CC0). Places: GeoNames (CC BY 4.0).'
    },
    'delete_account': {'es': 'Borrar mi cuenta', 'en': 'Delete my account'},
    'delete_account_confirm': {
      'es': 'Se borrarán tu perfil, tus partidas y tu posición en los rankings. No se puede deshacer.',
      'en': 'Your profile, games and ranking positions will be deleted. This cannot be undone.'
    },
    'delete': {'es': 'Borrar', 'en': 'Delete'},
    'save': {'es': 'Guardar', 'en': 'Save'},
    'guest': {'es': 'Invitado', 'en': 'Guest'},
    'achievements_title': {'es': 'Logros ({count})', 'en': 'Achievements ({count})'},
    // Diseño nuevo, logros y Hall of Fame
    'tab_achievements': {'es': 'Logros', 'en': 'Achievements'},
    'see_all': {'es': 'Ver todos', 'en': 'See all'},
    'now_showing': {'es': 'En cartelera hoy', 'en': 'Now showing'},
    'ten_questions': {'es': '10 preguntas', 'en': '10 questions'},
    'up_to_points': {'es': 'Hasta {max} pts', 'en': 'Up to {max} pts'},
    'with_media': {'es': 'Fotos, música y tráileres', 'en': 'Stills, music and trailers'},
    'ach_next': {'es': 'Siguiente logro', 'en': 'Next achievement'},
    'special_today': {'es': '¡Hoy es día especial! +{p} puntos extra', 'en': 'Special day today! +{p} bonus points'},
    'special_soon': {'es': 'Día especial dentro de {d} días', 'en': 'Special day in {d} days'},
    'ach_guest': {
      'es': 'Estos son los logros que te esperan. Crea una cuenta gratis para empezar a conseguirlos.',
      'en': 'These are the achievements waiting for you. Create a free account to start unlocking them.'
    },
    'ach_all': {'es': 'Todos', 'en': 'All'},
    'ach_unlocked_label': {'es': 'logros conseguidos', 'en': 'achievements unlocked'},
    'ach_points_hint': {
      'es': 'Cada logro suma puntos extra a tu ranking mensual.',
      'en': 'Every achievement adds bonus points to your monthly ranking.'
    },
    'ach_got': {'es': 'Conseguido · +{p} pts', 'en': 'Unlocked · +{p} pts'},
    'ach_reward': {'es': 'Recompensa: +{p} pts', 'en': 'Reward: +{p} pts'},
    'ach_new': {'es': '¡Nuevo logro!', 'en': 'New achievement!'},
    'ach_family_streak': {'es': 'Rachas', 'en': 'Streaks'},
    'ach_family_games': {'es': 'Partidas', 'en': 'Games'},
    'ach_family_master': {'es': 'Críticas', 'en': 'Reviews'},
    'ach_family_points': {'es': 'Taquilla', 'en': 'Box office'},
    'ach_family_clean': {'es': 'Velocidad', 'en': 'Speed'},
    'ach_family_social': {'es': 'Comunidad', 'en': 'Community'},
    'ach_special': {'es': 'Medalla especial', 'en': 'Special medal'},
    'ach_special_got': {'es': 'Conseguida · ¡gracias por unirte!', 'en': 'Unlocked · thanks for joining!'},
    'ach_special_hint': {
      'es': 'Medalla especial: no suma puntos al ranking.',
      'en': 'Special medal: it adds no ranking points.'
    },
    'follow_title': {'es': 'Únete a la comunidad DidacCine', 'en': 'Join the DidacCine community'},
    'follow_text': {
      'es': 'Estrenos, retos y curiosidades de cine cada día. Visítanos y llévate dos medallas especiales y el marco dorado de fan.',
      'en': 'Premieres, challenges and movie trivia every day. Visit us and get two special medals and the golden fan frame.'
    },
    'follow_guest': {
      'es': 'Crea una cuenta para guardar tus medallas.',
      'en': 'Create an account to keep your medals.'
    },
    'follow_done': {
      'es': '¡Ya eres fan! Gracias por acompañarnos.',
      'en': 'You are a fan! Thanks for joining us.'
    },
    'fan_badge': {'es': 'Fan de DidacCine', 'en': 'DidacCine fan'},
    'hall_title': {'es': 'Hall of Fame', 'en': 'Hall of Fame'},
    'hall_empty': {
      'es': 'Aún no hay campeones. El primer podio llega al cerrar este mes.',
      'en': 'No champions yet. The first podium arrives when this month ends.'
    },
    'hall_hint': {
      'es': 'Los tres mejores de cada mes se quedan aquí para siempre.',
      'en': 'The top three of every month stay here forever.'
    },
    'close': {'es': 'Cerrar', 'en': 'Close'},
    'next': {'es': 'Siguiente', 'en': 'Next'},
    'great': {'es': '¡Genial!', 'en': 'Great!'},
    // Errores del servidor
    'err_alias_invalid': {'es': 'El alias no es válido.', 'en': 'Invalid username.'},
    'err_alias_taken': {'es': 'Ese alias ya existe.', 'en': 'That username is taken.'},
    'err_alias_banned': {'es': 'Ese alias no está permitido.', 'en': 'That username is not allowed.'},
    'err_invalid_location': {'es': 'Elige un país y una ciudad de la lista.', 'en': 'Pick a country and a city from the list.'},
    'err_invalid_birth_year': {'es': 'Año de nacimiento no válido.', 'en': 'Invalid year of birth.'},
    'err_weak_password': {'es': 'La contraseña debe tener al menos 8 caracteres.', 'en': 'The password must have at least 8 characters.'},
    'err_login': {'es': 'Alias o contraseña incorrectos.', 'en': 'Wrong username or password.'},
    'err_recovery': {'es': 'El alias o el código no son correctos.', 'en': 'Wrong username or code.'},
    'err_recovery_locked': {'es': 'Demasiados intentos. Espera 15 minutos.', 'en': 'Too many attempts. Wait 15 minutes.'},
    'err_no_jokers_left': {'es': 'No te quedan comodines esta semana.', 'en': 'No jokers left this week.'},
    'err_joker_not_allowed': {'es': 'Esta pregunta no admite comodín.', 'en': 'No joker for this question.'},
    'err_location_change_too_soon': {'es': 'Solo puedes cambiar de ciudad una vez cada 30 días.', 'en': 'You can only change city once every 30 days.'},
    'err_too_many_reports': {'es': 'Has enviado muchos reportes hoy.', 'en': 'You have sent many reports today.'},
  };

  static String t(String key, [Map<String, Object>? params]) {
    var s = _t[key]?[lang] ?? _t[key]?['es'] ?? key;
    params?.forEach((k, v) => s = s.replaceAll('{$k}', '$v'));
    return s;
  }

  /// Elige el idioma de un texto que viene del servidor como {"es": ..., "en": ...}.
  static String pick(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is Map) {
      return (value[lang] ?? value['es'] ?? value.values.first ?? '').toString();
    }
    return value.toString();
  }
}

String tr(String key, [Map<String, Object>? params]) => Strings.t(key, params);
