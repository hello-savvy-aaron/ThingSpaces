import { Application } from '@hotwired/stimulus';
import PasswordToggleController from '../../../app/javascript/controllers/password_toggle_controller';

describe('PasswordToggleController', () => {
  let application;
  let container;

  beforeEach(() => {
    application = Application.start();
    application.register('password-toggle', PasswordToggleController);

    container = document.createElement('div');
    container.innerHTML = `
      <div data-controller="password-toggle">
        <input type="password" data-password-toggle-target="input" />
        <input type="checkbox" data-password-toggle-target="checkbox" />
        <button data-action="click->password-toggle#toggle">Toggle</button>
      </div>
    `;
    document.body.appendChild(container);
  });

  afterEach(() => {
    application.stop();
    container.remove();
  });

  test('toggles password visibility to text', () => {
    const input = container.querySelector('[data-password-toggle-target="input"]');
    const checkbox = container.querySelector('[data-password-toggle-target="checkbox"]');
    const button = container.querySelector('button');

    expect(input.type).toBe('password');
    expect(checkbox.checked).toBe(false);

    button.click();

    expect(input.type).toBe('text');
    expect(checkbox.checked).toBe(true);
  });

  test('toggles password visibility back to password', () => {
    const input = container.querySelector('[data-password-toggle-target="input"]');
    const checkbox = container.querySelector('[data-password-toggle-target="checkbox"]');
    const button = container.querySelector('button');

    // Toggle to text
    button.click();
    expect(input.type).toBe('text');

    // Toggle back to password
    button.click();
    expect(input.type).toBe('password');
    expect(checkbox.checked).toBe(false);
  });
});
