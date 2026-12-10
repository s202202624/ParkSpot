abort 'Demo seeds are for development only.' if Rails.env.production?
[
  ['Student Demo', 'student@parkspot.test', 'student'],
  ['Staff Demo', 'staff@parkspot.test', 'staff'],
  ['Transport Officer', 'admin@parkspot.test', 'admin']
].each do |name, email, role|
  User.find_or_create_by!(email: email) do |u|
    u.name = name
    u.role = role
    u.password = 'DemoPass123!'
  end
end
