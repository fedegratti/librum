json.extract! @user, :id, :name, :email_address, :role
json.token Current.session.token
