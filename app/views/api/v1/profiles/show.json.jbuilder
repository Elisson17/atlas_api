json.extract! @user, :id, :email, :first_name, :last_name, :username, :bio, :google_connected, :online_status, :created_at
json.avatar_url @user.avatar.attached? ? FileService.url(@user.avatar) : nil
