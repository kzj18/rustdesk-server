use hbbs::jwt;

const TEST_SECRET: &str = "test-jwt-secret";

#[test]
fn valid_token_round_trip() {
    let token = jwt::generate_token_with_secret(1, 3600, TEST_SECRET).unwrap();
    assert!(jwt::verify_token_with_secret(&token, TEST_SECRET).is_ok());
}

#[test]
fn wrong_secret_is_rejected() {
    let token = jwt::generate_token_with_secret(1, 3600, TEST_SECRET).unwrap();
    assert!(jwt::verify_token_with_secret(&token, "different-secret").is_err());
}

#[test]
fn expired_token_is_rejected() {
    let token = jwt::generate_token_with_secret(1, -1, TEST_SECRET).unwrap();
    assert!(jwt::verify_token_with_secret(&token, TEST_SECRET).is_err());
}

#[test]
fn empty_secret_is_rejected() {
    assert!(jwt::generate_token_with_secret(1, 3600, "").is_err());
    assert!(jwt::verify_token_with_secret("not-a-token", "").is_err());
}

#[test]
fn malformed_token_is_rejected() {
    assert!(jwt::verify_token_with_secret("not-a-token", TEST_SECRET).is_err());
}
