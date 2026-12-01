// Reglas del prototipo: nombre 2-60 caracteres; celular boliviano de 8 dígitos.
export function validateOrder({name, phone}) {
  const cleanName = typeof name === 'string' ? name.normalize('NFC').trim().replace(/\s+/gu, ' ') : '';
  const cleanPhone = typeof phone === 'string' ? phone.trim() : '';
  const errors = {};
  if (cleanName.length < 2 || cleanName.length > 60 ||
      !/^[\p{L}\p{M}]+(?:[ '\u2019-][\p{L}\p{M}]+)*$/u.test(cleanName)) {
    errors.name = 'Escribe un nombre válido de 2 a 60 caracteres, sin números.';
  }
  if (!/^[67]\d{7}$/.test(cleanPhone)) {
    errors.phone = 'Escribe 8 dígitos, empezando por 6 o 7, sin +591.';
  }
  return {valid: Object.keys(errors).length === 0, errors,
    values: {name: cleanName, phone: cleanPhone}};
}
