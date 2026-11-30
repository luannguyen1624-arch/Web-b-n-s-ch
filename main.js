const form = document.getElementById('loginForm');
const email = document.getElementById('email');
const password = document.getElementById('password');
const emailError = document.getElementById('emailError');
const passwordError = document.getElementById('passwordError');
const formMessage = document.getElementById('formMessage');

document.getElementById('togglePassword').addEventListener('click', function () {
  const show = password.type === 'password';
  password.type = show ? 'text' : 'password';
  this.textContent = show ? 'Ẩn' : 'Hiện';
});

form.addEventListener('submit', function (event) {
  event.preventDefault();

  emailError.textContent = '';
  passwordError.textContent = '';
  formMessage.textContent = '';

  const emailValue = email.value.trim();
  const passwordValue = password.value;
  let valid = true;

  if (!emailValue) {
    emailError.textContent = 'Vui lòng nhập email.';
    valid = false;
  } else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(emailValue)) {
    emailError.textContent = 'Email không đúng định dạng.';
    valid = false;
  }

  if (!passwordValue) {
    passwordError.textContent = 'Vui lòng nhập mật khẩu.';
    valid = false;
  }

  if (valid) {
    formMessage.textContent =
      'Thông tin hợp lệ về mặt định dạng. Cần kết nối backend để đăng nhập tài khoản thật.';
  }
});

document.getElementById('forgotLink').addEventListener('click', function (event) {
  event.preventDefault();
  formMessage.textContent = 'Chức năng quên mật khẩu sẽ được phát triển sau.';
});

document.getElementById('signupLink').addEventListener('click', function (event) {
  event.preventDefault();
  formMessage.textContent = 'Trang đăng ký sẽ được xây dựng ở bước tiếp theo.';
});
